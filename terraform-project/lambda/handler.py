import json
import os
import boto3

sns = boto3.client("sns")

TF_USER = os.environ["TERRAFORM_USER_NAME"]
SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]
ALLOWED_RESOURCES = {
    item.strip()
    for item in os.environ.get("ALLOWED_RESOURCES", "").split(",")
    if item.strip()
}

MUTATING_PREFIXES = (
    "Create", "Delete", "Modify", "Update", "Put", "Attach",
    "Detach", "Authorize", "Revoke", "Run", "Terminate", "Stop", "Start"
)


def extract_actor(detail: dict) -> str:
    identity = detail.get("userIdentity", {})
    id_type = identity.get("type", "")
    if id_type == "IAMUser":
        return identity.get("userName", "")
    if id_type == "AssumedRole":
        arn = identity.get("arn", "")
        return arn.split("/")[-1] if "/" in arn else arn
    return identity.get("userName") or identity.get("arn") or id_type


def extract_resources(detail: dict) -> list[str]:
    found = []
    for res in detail.get("resources", []):
        if res.get("ARN"):
            found.append(res["ARN"])
    req = detail.get("requestParameters") or {}
    for key in ("instanceId", "bucketName", "dbInstanceIdentifier", "groupId", "vpcId"):
        val = req.get(key)
        if isinstance(val, str):
            found.append(val)
        elif isinstance(val, list):
            found.extend(str(v) for v in val)
    return found


def lambda_handler(event, context):
    detail = event.get("detail", {})
    event_name = detail.get("eventName", "")

    if not event_name.startswith(MUTATING_PREFIXES):
        return {"status": "ignored", "reason": "read-only event"}

    actor = extract_actor(detail)
    if actor == TF_USER:
        return {"status": "ignored", "reason": "terraform user"}

    resources = extract_resources(detail)
    untracked = [r for r in resources if r not in ALLOWED_RESOURCES] if ALLOWED_RESOURCES else resources

    message = {
        "alert": "Unauthorized or out-of-band AWS change detected",
        "actor": actor,
        "eventSource": detail.get("eventSource"),
        "eventName": event_name,
        "region": event.get("detail-type"),
        "awsRegion": detail.get("awsRegion"),
        "sourceIPAddress": detail.get("sourceIPAddress"),
        "resources": resources,
        "untracked_resources": untracked,
    }

    sns.publish(
        TopicArn=SNS_TOPIC_ARN,
        Subject=f"AWS Drift Alert: {event_name} by {actor or 'unknown'}",
        Message=json.dumps(message, indent=2),
    )
    return {"status": "alerted", "actor": actor, "eventName": event_name}

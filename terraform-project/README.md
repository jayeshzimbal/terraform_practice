AWS API Call (EC2 / VPC / Security Group / etc.)
        │
        ▼
AWS CloudTrail (Management Events)
        │
        ▼
Amazon EventBridge (default bus, rule: tf-event-bridge)
        │
        ▼
AWS Lambda (terraform, Python 3.14)
        │  ├── Filters read-only & TERRAFORM_USER_NAME events
        │  └── Extracts actor & resource IDs/ARNs
        ▼
Amazon SNS (topic: sns-for-lmda)
        │
        ▼
Email Subscription (Confirmed endpoint)

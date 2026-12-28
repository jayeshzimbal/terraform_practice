resource "aws_iam_user" "tf" {
  name = "terraform"
  force_destroy = true #tells Terraform: "Go ahead 
                       #and delete those extra keys/login profile for me 
                       #so the user can be deleted."


  tags = {
    tag-key = "user_tf"
  }
}

resource "aws_iam_access_key" "tf" {
  user = aws_iam_user.tf.name
}

# data "aws_iam_policy_document" "lb_ro" {
#   statement {
#     effect    = "Allow"
#     actions   = ["ec2:Describe*"]
#     resources = ["*"]
#   }
# }


#####```````attach created inline policy to user which is created by above data block


# resource "aws_iam_user_policy" "tf" {
#   name   = "test"
#   user   = aws_iam_user.lb.name
#   policy = data.aws_iam_policy_document.lb_ro.json
# }

resource "aws_iam_user_policy_attachment" "test-attach" {
  user       = aws_iam_user.tf.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
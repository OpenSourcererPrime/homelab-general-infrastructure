data "aws_iam_policy_document" "cert_manager_policy" {
  statement {
    actions = [
      "route53:GetChange",
    ]
    resources = ["arn:aws:route53:::change/*"]
  }

  statement {
    actions = [
      "route53:ChangeResourceRecordSets",
      "route53:ListResourceRecordSets",
    ]
    resources = ["arn:aws:route53:::hostedzone/${aws_route53_zone.main.zone_id}"]
    condition {
      test     = "ForAllValues:StringEquals"
      variable = "route53:ChangeResourceRecordSetsRecordTypes"
      values   = ["TXT"]
    }
  }

  statement {
    actions   = ["route53:ListHostedZonesByName"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "cert_manager_policy" {
  name        = "cert-manager-policy"
  description = "Policy for cert-manager to manage Route 53 DNS records"
  policy      = data.aws_iam_policy_document.cert_manager_policy.json
}

resource "aws_iam_user" "cert_manager_user" {
  name = "cert-manager-user"
}

resource "aws_iam_user_policy_attachment" "cert_manager_user_policy_attachment" {
  user       = aws_iam_user.cert_manager_user.name
  policy_arn = aws_iam_policy.cert_manager_policy.arn
}

resource "aws_iam_access_key" "cert_manager_access_key" {
  user = aws_iam_user.cert_manager_user.name
}

output "cert_manager_access_key_id" {
  value       = aws_iam_access_key.cert_manager_access_key.id
  description = "Access Key ID for cert-manager IAM user"
  sensitive   = true
}

output "cert_manager_secret_access_key" {
  value       = aws_iam_access_key.cert_manager_access_key.secret
  description = "Secret Access Key for cert-manager IAM user"
  sensitive   = true
}

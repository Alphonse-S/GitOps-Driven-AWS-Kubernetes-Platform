# create eks cluster
resource "aws_eks_cluster" "microservice_cluster" {
  name     = "microservice-cluster"
  version  = "1.31"

  role_arn = aws_iam_role.eks_cluster.arn

  vpc_config {
    subnet_ids         = [aws_subnet.public_1.id, aws_subnet.public_2.id]
    security_group_ids = [aws_security_group.eks_fargate_sg.id]
    endpoint_public_access = true
    endpoint_private_access = false
  }

  access_config {
    authentication_mode = "API"
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]
}

# create eks fargate
resource "aws_eks_fargate_profile" "fargate_profile" {
  cluster_name           = aws_eks_cluster.microservice_cluster.name
  fargate_profile_name   = "microservice-fargate-profile"
  pod_execution_role_arn = aws_iam_role.fargate_execution.arn
  subnet_ids             = [aws_subnet.private_1.id, aws_subnet.private_2.id]

  selector {
    namespace = "default"
    labels = {
      run = "fargate"
    }
  }
}

# create security group for eks cluster and fargate
resource "aws_security_group" "eks_fargate_sg" {
  name        = "eks-fargate-sg"
  description = "Allow inbound HTTP for Fargate pods"
  vpc_id      = aws_vpc.eks_vpc.id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "eks-fargate-sg"
  }
}

resource "aws_ecr_repository" "microservice" {
  name                 = "flask-app"

   image_scanning_configuration {
    scan_on_push = true
  }

}
resource "aws_iam_role" "eks_cluster_role" {
  name = "eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy_attachment" "eks_policy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}
resource "aws_security_group" "cluster_sg" {
  name   = "eks-cluster-sg"
  vpc_id = var.vpc_id

  ingress {
    description     = "Cluster to node"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
  }

  
}
resource "aws_eks_cluster" "project_cluster" {
    name = "project_cluster"
  
    role_arn = aws_iam_role.eks_cluster_role.arn

vpc_config {
    subnet_ids =  var.subnet_ids
    endpoint_public_access  = true
    endpoint_private_access = true 
  }
    
  depends_on = [
    aws_iam_role_policy_attachment.eks_policy
  ]
 }


resource "aws_iam_role" "eks_node_role" {
  name = "eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy_attachment" "worker_node" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}
resource "aws_iam_role_policy_attachment" "cni_policy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}
resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_security_group" "node_sg" {
  name   = "eks-node-sg"
  vpc_id = var.vpc_id

ingress {
  description = "Node to node communication"
  protocol    = "-1"
  from_port   = 0
  to_port     = 0
  self        = true
}

 ingress {
  description     = "Cluster to worker nodes"
  protocol        = "tcp"
  from_port       = 1025
  to_port         = 65535
  security_groups = [aws_security_group.cluster_sg.id]
}


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_launch_template" "node_lt" {
  name_prefix = "eks-node-"
  instance_type = "t3.small"
  vpc_security_group_ids = [
    aws_security_group.node_sg.id
  ]
}
resource "aws_eks_node_group" "project_ng" {
    cluster_name = aws_eks_cluster.project_cluster.name
    node_group_name = "private_ng"
    node_role_arn = aws_iam_role.eks_node_role.arn
    subnet_ids = var.subnet_ids
    launch_template {
    id      = aws_launch_template.node_lt.id
    version = "$Latest"
  }
    scaling_config {
    desired_size = 2
    max_size     = 5
    min_size     = 1
  }

  depends_on = [
    aws_iam_role_policy_attachment.worker_node,
    aws_iam_role_policy_attachment.cni_policy,
    aws_iam_role_policy_attachment.ecr_read
  ]
  
}
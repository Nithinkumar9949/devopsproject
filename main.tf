module vpc{
    source = "./terraform/vpc"
}

module "eks" {
  source = "./terraform/eks"
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.subnet_ids
}
output "vpc_details" {
  value = {
    vpc_id         = aws_vpc.vpc_demo.id
    gateway_id     = aws_internet_gateway.gtw_demo.id
    route_table_id = aws_route_table.route_tbl_demo.id
    subnet_ids     = { for key, value in aws_subnet.subnets : key => value.id }
  }
}

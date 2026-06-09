# Creating VPC
resource "aws_vpc" "myvpc" {
  cidr_block = var.vpn_cidr
}

#Creating Subnets
resource "aws_subnet" "subnet1" {
  vpc_id            = aws_vpc.myvpc.id
  cidr_block        = var.subnet1_cidr
  availability_zone = var.subnet1_az
  map_public_ip_on_launch = true
}

resource "aws_subnet" "subnet2" {
  vpc_id            = aws_vpc.myvpc.id
  cidr_block        = var.subnet2_cidr
  availability_zone = var.subnet2_az
  map_public_ip_on_launch = true
}

#Creating Internet Gateway
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.myvpc.id
}

#Creating Route Table
resource "aws_route_table" "rt" {
    vpc_id = aws_vpc.myvpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
}

#Creating Subnet Association
resource "aws_route_table_association" "rta1" {
    subnet_id = aws_subnet.subnet1.id
    route_table_id = aws_route_table.rt.id
}

resource "aws_route_table_association" "rta2" {
    subnet_id = aws_subnet.subnet2.id
    route_table_id = aws_route_table.rt.id
}

#Creating Security Groups
resource "aws_security_group" "websg" {
    name = "web-sg"
    vpc_id = aws_vpc.myvpc.id

    ingress {
        description = "HTTP from VPC"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        description = "SSH"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "web-sg"
    }
}

#Creating S3 Bucket
resource "aws_s3_bucket" "mybucket" {
    bucket = var.s3_bucket_name
}

#Creating EC2 Instance with User Data and VPC
resource "aws_instance" "webserver1" {
    ami = var.ami_id
    instance_type = var.instance_type
    vpc_security_group_ids = [aws_security_group.websg.id]
    subnet_id = aws_subnet.subnet1.id
    user_data_base64 = base64encode(file(var.webserver1_userdata_file))
    key_name = var.key_pair_name
    tags = {
        Name = var.webserver1_Name
    }
}

resource "aws_instance" "webserver2" {
    ami = var.ami_id
    instance_type = var.instance_type
    vpc_security_group_ids = [aws_security_group.websg.id]
    subnet_id = aws_subnet.subnet2.id
    user_data_base64 = base64encode(file(var.webserver2_userdata_file))
    key_name = var.key_pair_name
    tags = {
        Name = var.webserver2_Name
    }
}





#Create alb
resource "aws_lb" "myalb" {
    name = "myalb"
    internal = false
    load_balancer_type = "application"

    security_groups = [aws_security_group.websg.id]
    subnets = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]

    tags = {
        Name = "myalb"
    }
}

#Creating Load Balancer
resource "aws_lb_target_group" "mytg" {
    name = "mytg"
    port = 80
    protocol = "HTTP"
    vpc_id = aws_vpc.myvpc.id

    health_check {
        path = "/"
        port = "traffic-port"
    }

    tags = {
        Name = "mytg"
    }
}

#Attaching Load Balancer to Target Group
resource "aws_lb_target_group_attachment" "webserver1" {
    target_group_arn = aws_lb_target_group.mytg.arn
    target_id = aws_instance.webserver1.id
    port = 80
}

resource "aws_lb_target_group_attachment" "webserver2" {
    target_group_arn = aws_lb_target_group.mytg.arn
    target_id = aws_instance.webserver2.id
    port = 80
}

resource "aws_lb_listener" "mylistener" {
    load_balancer_arn = aws_lb.myalb.arn
    port = 80
    protocol = "HTTP"

    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.mytg.arn
    }
}

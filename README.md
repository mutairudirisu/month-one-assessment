# TechCorp AWS Infrastructure - Terraform Deployment

This repository contains Terraform configuration for deploying TechCorp's highly available web application infrastructure on AWS.

## Architecture Overview

The infrastructure includes:
- **VPC** with public and private subnets across 2 availability zones
- **Application Load Balancer** distributing traffic to web servers
- **Web Servers** (2x t3.micro) running Apache in private subnets
- **Database Server** (1x t3.small) running PostgreSQL in private subnet
- **Bastion Host** (1x t3.micro) for secure administrative access
- **NAT Gateways** for private subnet internet access
- **Security Groups** with proper access controls

## Prerequisites

Before deploying this infrastructure, ensure you have:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```
3. **Terraform** installed (version 1.0+)
   ```bash
   # Download from: https://www.terraform.io/downloads
   terraform --version
   ```
4. **SSH Key Pair** created in your AWS region
   ```bash
   # Create a key pair in AWS Console or via CLI:
   aws ec2 create-key-pair --key-name techcorp-key --query 'KeyMaterial' --output text > techcorp-key.pem
   chmod 400 techcorp-key.pem
   ```
5. **Your Public IP Address** for bastion access
   ```bash
   # Find your IP:
   curl https://checkip.amazonaws.com
   ```

## File Structure

```
terraform-assessment/
├── main.tf                      # Main infrastructure resources
├── variables.tf                 # Variable declarations
├── outputs.tf                   # Output definitions
├── terraform.tfvars.example     # Example variables file
├── user_data/
│   ├── web_server_setup.sh     # Web server configuration script
│   └── db_server_setup.sh      # Database server configuration script
├── evidence/                    # Screenshots folder
└── README.md                    # This file
```

## Deployment Instructions

### Step 1: Clone and Configure

1. Clone this repository:
   ```bash
   git clone https://github.com/yourusername/month-one-assessment.git
   cd month-one-assessment
   ```

2. Create your variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. Edit `terraform.tfvars` with your values:
   ```hcl
   aws_region            = "us-east-1"
   key_pair_name         = "your-key-pair-name"
   my_ip                 = "YOUR_PUBLIC_IP/32"
   bastion_instance_type = "t3.micro"
   web_instance_type     = "t3.micro"
   db_instance_type      = "t3.small"
   ```

### Step 2: Initialize Terraform

Initialize the Terraform working directory:
```bash
terraform init
```

This will download the required AWS provider plugins.

### Step 3: Plan the Deployment

Review the infrastructure that will be created:
```bash
terraform plan
```

**📸 Take a screenshot of the plan output for your submission.**

### Step 4: Deploy the Infrastructure

Apply the Terraform configuration:
```bash
terraform apply
```

Type `yes` when prompted to confirm the deployment.

**📸 Take a screenshot of the apply completion for your submission.**

This will take approximately 5-10 minutes to complete.

### Step 5: Retrieve Outputs

After deployment, view the important outputs:
```bash
terraform output
```

You should see:
- VPC ID
- Load Balancer DNS name
- Bastion public IP
- Web server private IPs
- Database server private IP

## Accessing the Infrastructure

### 1. Access the Web Application

Open your browser and navigate to the Load Balancer DNS name:
```
http://<load-balancer-dns-name>
```

**📸 Take a screenshot showing the web page with instance information.**

Refresh the page multiple times to see traffic distributed between both web servers.

### 2. SSH to Bastion Host

Connect to the bastion host:
```bash
ssh -i techcorp-key.pem ec2-user@<bastion-public-ip>
```

Or using password authentication (demo user):
```bash
ssh demouser@<bastion-public-ip>
# Password: DemoPass123!
```

**📸 Take a screenshot of successful SSH connection to bastion.**

### 3. SSH from Bastion to Web Servers

From the bastion host, connect to web servers:
```bash
# Using SSH key (if you copied it to bastion)
ssh -i techcorp-key.pem ec2-user@<web-server-private-ip>

# Or using password authentication (demo user)
ssh webadmin@<web-server-private-ip>
# Password: WebAdmin123!
```

**📸 Take a screenshot of successful SSH connection to web server from bastion.**

### 4. SSH from Bastion to Database Server

From the bastion host, connect to the database server:
```bash
# Using SSH key
ssh -i techcorp-key.pem ec2-user@<database-private-ip>

# Or using password authentication (demo user)
ssh dbadmin@<database-private-ip>
# Password: DbAdmin123!
```

**📸 Take a screenshot of successful SSH connection to database server from bastion.**

### 5. Connect to PostgreSQL Database

Once connected to the database server, access PostgreSQL:
```bash
# Connect to PostgreSQL
sudo -u postgres psql

# Or connect to the techcorp database directly
psql -h localhost -U techcorp_user -d techcorp_db
# Password: TechCorp2024!

# List databases
\l

# Connect to techcorp_db
\c techcorp_db

# List tables
\dt

# Query sample data
SELECT * FROM app_info;

# Exit
\q
```

**📸 Take a screenshot of successful PostgreSQL connection and query results.**

## Verification Checklist

Ensure you have screenshots of:
- [ ] Terraform plan output
- [ ] Terraform apply completion
- [ ] AWS Console showing VPC resources
- [ ] AWS Console showing EC2 instances
- [ ] AWS Console showing Load Balancer
- [ ] Load Balancer serving web pages (with instance info visible)
- [ ] SSH access to bastion host
- [ ] SSH access to web server from bastion
- [ ] SSH access to database server from bastion
- [ ] PostgreSQL connection and query results

## Cleanup Instructions

To avoid ongoing AWS charges, destroy the infrastructure when done:

### Step 1: Plan Destroy
```bash
terraform plan -destroy
```

### Step 2: Destroy Infrastructure
```bash
terraform destroy
```

Type `yes` when prompted to confirm.

This will remove all created resources including:
- EC2 instances
- Load Balancer and Target Groups
- NAT Gateways and Elastic IPs
- Subnets and Route Tables
- Internet Gateway
- VPC
- Security Groups

### Step 3: Verify Cleanup

Check the AWS Console to ensure all resources are deleted.

## Troubleshooting

### Issue: Terraform init fails
**Solution**: Ensure AWS credentials are configured correctly:
```bash
aws configure list
```

### Issue: Key pair not found
**Solution**: Verify the key pair exists in your AWS region:
```bash
aws ec2 describe-key-pairs --region us-east-1
```

### Issue: Cannot SSH to bastion
**Solution**: 
- Verify your IP address in terraform.tfvars
- Check security group rules in AWS Console
- Ensure key pair permissions: `chmod 400 techcorp-key.pem`

### Issue: Web servers not responding
**Solution**: 
- Wait 2-3 minutes for user data scripts to complete
- Check instance status in AWS Console
- View user data logs: `sudo cat /var/log/cloud-init-output.log`

### Issue: Cannot connect to PostgreSQL
**Solution**:
- Verify PostgreSQL is running: `sudo systemctl status postgresql`
- Check PostgreSQL logs: `sudo cat /var/lib/pgsql/data/log/postgresql-*.log`

## Important Notes

### Security Considerations (Production Recommendations)

⚠️ **This configuration is for assessment purposes. For production use:**

1. **Remove password authentication** - Use SSH keys only
2. **Use AWS Secrets Manager** - Store database credentials securely
3. **Enable encryption** - Use encrypted EBS volumes and RDS with encryption
4. **Implement WAF** - Add AWS WAF for application protection
5. **Use private subnets for ALB** - Consider internal load balancer with CloudFront
6. **Enable VPC Flow Logs** - For network monitoring
7. **Implement backup strategy** - Use AWS Backup or snapshots
8. **Use RDS instead of EC2** - For managed database service
9. **Enable CloudWatch monitoring** - Set up alarms and dashboards
10. **Implement auto-scaling** - For handling variable load

### Cost Considerations

This infrastructure will incur AWS charges for:
- EC2 instances (4 total)
- NAT Gateways (2) - **Highest cost**
- Elastic IPs
- Load Balancer
- Data transfer

**Estimated cost**: ~$3-5 per day

**Remember to destroy resources after assessment!**

## Credentials Reference

### SSH Users (Password Authentication)
- **Bastion**: `demouser` / `DemoPass123!`
- **Web Servers**: `webadmin` / `WebAdmin123!`
- **Database Server**: `dbadmin` / `DbAdmin123!`

### PostgreSQL Database
- **Database**: `techcorp_db`
- **User**: `techcorp_user`
- **Password**: `TechCorp2024!`

**⚠️ Note**: These are demo credentials for assessment purposes only. Never use such credentials in production!

## Support

For issues or questions:
- Review Terraform documentation: https://www.terraform.io/docs
- Check AWS documentation: https://docs.aws.amazon.com
- Review assessment requirements document

## Author

Created for TechCorp Month 1 Assessment

## License

This project is for educational purposes as part of the TechCorp assessment.
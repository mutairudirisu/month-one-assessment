#!/bin/bash
# Update system packages
yum update -y

# Install Apache web server
yum install -y httpd

# Get instance metadata
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
AVAILABILITY_ZONE=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)
PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)

# Create a simple HTML page with instance information
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TechCorp Web Server</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
            background-color: #f0f0f0;
        }
        .container {
            background-color: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        h1 {
            color: #0066cc;
        }
        .info {
            background-color: #e8f4f8;
            padding: 15px;
            border-left: 4px solid #0066cc;
            margin: 20px 0;
        }
        .info p {
            margin: 10px 0;
        }
        .label {
            font-weight: bold;
            color: #333;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 TechCorp Web Application</h1>
        <p>Welcome to TechCorp's highly available web infrastructure!</p>
        
        <div class="info">
            <h2>Server Information</h2>
            <p><span class="label">Instance ID:</span> $INSTANCE_ID</p>
            <p><span class="label">Availability Zone:</span> $AVAILABILITY_ZONE</p>
            <p><span class="label">Private IP:</span> $PRIVATE_IP</p>
            <p><span class="label">Server Time:</span> $(date)</p>
        </div>
        
        <p>This instance is part of a load-balanced, multi-AZ architecture.</p>
    </div>
</body>
</html>
EOF

# Enable password authentication for SSH (for demo purposes)
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

# Create a demo user for SSH access
useradd -m webadmin
echo "webadmin:WebAdmin123!" | chpasswd

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Configure firewall (if enabled)
systemctl status firewalld && {
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --reload
}
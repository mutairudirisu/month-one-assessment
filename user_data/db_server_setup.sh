#!/bin/bash
# Update system packages
yum update -y

# Install PostgreSQL
amazon-linux-extras install postgresql14 -y

# Install PostgreSQL server
yum install -y postgresql-server postgresql-contrib

# Initialize PostgreSQL database
postgresql-setup initdb

# Configure PostgreSQL to accept connections from web servers
# Backup original config
cp /var/lib/pgsql/data/postgresql.conf /var/lib/pgsql/data/postgresql.conf.bak
cp /var/lib/pgsql/data/pg_hba.conf /var/lib/pgsql/data/pg_hba.conf.bak

# Configure PostgreSQL to listen on all interfaces
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /var/lib/pgsql/data/postgresql.conf

# Allow connections from private subnets (10.0.0.0/16)
cat >> /var/lib/pgsql/data/pg_hba.conf <<EOF

# Allow connections from private subnets
host    all             all             10.0.0.0/16             md5
EOF

# Start and enable PostgreSQL
systemctl start postgresql
systemctl enable postgresql

# Create a database and user for the application
sudo -u postgres psql <<EOF
-- Create a database
CREATE DATABASE techcorp_db;

-- Create a user with password
CREATE USER techcorp_user WITH ENCRYPTED PASSWORD 'TechCorp2024!';

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE techcorp_db TO techcorp_user;

-- Create a sample table
\c techcorp_db
CREATE TABLE IF NOT EXISTS app_info (
    id SERIAL PRIMARY KEY,
    app_name VARCHAR(100),
    version VARCHAR(20),
    deployed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO app_info (app_name, version) VALUES ('TechCorp Web App', '1.0.0');

-- Grant table privileges
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO techcorp_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO techcorp_user;
EOF

# Enable password authentication for SSH (for demo purposes)
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd

# Create a demo user for SSH access
useradd -m dbadmin
echo "dbadmin:DbAdmin123!" | chpasswd

# Log the setup completion
echo "PostgreSQL setup completed at $(date)" > /var/log/db_setup.log
echo "Database: techcorp_db" >> /var/log/db_setup.log
echo "User: techcorp_user" >> /var/log/db_setup.log
echo "Password: TechCorp2024!" >> /var/log/db_setup.log
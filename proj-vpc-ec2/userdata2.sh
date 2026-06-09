#!/bin/bash

# 1. Detect the OS / Package Manager
if [ -x "$(command -v apt-get)" ]; then
    # Ubuntu/Debian configuration
    PACKAGE_MANAGER="apt"
    $PACKAGE_MANAGER update -y
    $PACKAGE_MANAGER install -y apache2 awscli
    WEB_ROOT="/var/www/html"
    HTTPD_SERVICE="apache2"
    
elif [ -x "$(command -v yum)" ]; then
    # Amazon Linux/RHEL configuration
    PACKAGE_MANAGER="yum"
    $PACKAGE_MANAGER update -y
    $PACKAGE_MANAGER install -y httpd aws-cli
    WEB_ROOT="/var/www/html"
    HTTPD_SERVICE="httpd"
    
else
    echo "Unsupported operating system." >&2
    exit 1
fi

# 2. Ensure Apache is started and enabled on boot
systemctl start $HTTPD_SERVICE
systemctl enable $HTTPD_SERVICE

# 3. Get the instance ID using IMDSv2 (Token-based for security)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)

# 4. Download the images from S3 bucket (Optional - uncomment if needed)
# aws s3 cp s3://myterraformprojectbucket2023/project.webp $WEB_ROOT/project.png --acl public-read

# 5. Ensure the web root directory exists and set correct permissions
mkdir -p $WEB_ROOT

# 6. Create the HTML portfolio file
cat <<EOF > $WEB_ROOT/index.html
<!DOCTYPE html>
<html>
<head>
  <title>My Portfolio</title>
  <style>
    /* Add animation and styling for the text */
    @keyframes colorChange {
      0% { color: red; }
      50% { color: green; }
      100% { color: blue; }
    }
    h1 {
      animation: colorChange 2s infinite;
    }
  </style>
</head>
<body>
  <h1>Terraform Project Server 2</h1>
  <h2>Instance ID: <span style="color:green">$INSTANCE_ID</span></h2>
  <p>Welcome to all my lovely students</p>
</body>
</html>
EOF

# 7. Adjust ownership so Apache can read the file properly
if [ "$PACKAGE_MANAGER" = "apt" ]; then
    chown -R www-data:www-data $WEB_ROOT
else
    chown -R apache:apache $WEB_ROOT
fi
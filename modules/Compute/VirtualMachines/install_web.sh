apt-get update -y && apt-get upgrade -y
apt-get install -y nginx

echo "<h1> This is the videos server $(hostname)</h1>" > /var/www/html/Default.html
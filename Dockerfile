# Use a lightweight Nginx web server
FROM nginx:alpine

# Copy your file and rename it to index.html so it loads automatically
COPY go.html /usr/share/nginx/html/index.html

# Expose port 80 for web traffic
EXPOSE 80

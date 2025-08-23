FROM centos:7

# Fix repositories for CentOS 7 (EOL)
RUN cd /etc/yum.repos.d/ && \
    sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-* && \
    yum clean all && \
    yum makecache

# Install required packages
# Update this line in your Dockerfile to ensure cronie is installed
RUN yum update -y && \
    yum install -y openssh-clients glibc.i686 pam.i686 pam nano rsync wget xinetd gcc make httpd perl mod_ssl zip unzip yum-utils cronie sudo && \
    yum clean all

# Install EPEL and REMI repositories (updated URLs)
RUN yum install -y epel-release && \
    yum install -y https://rpms.remirepo.net/enterprise/remi-release-7.rpm && \
    yum clean all

# Enable PHP 7.0 and install PHP modules
RUN yum-config-manager --enable remi-php70 && \
    yum install -y php php-pgsql php-mysql php-common php-pdo php-opcache php-mcrypt php-imap php-mbstring php-soap php-xmlrpc php-pecl-ssh2 && \
    yum update -y ca-certificates && \
    yum clean all

# Configure PHP settings
RUN sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 5G/g' /etc/php.ini && \
    sed -i 's/max_file_uploads = 20/max_file_uploads = 200/g' /etc/php.ini && \
    sed -i 's/post_max_size = 8M/post_max_size = 5G/g' /etc/php.ini && \
    sed -i 's/memory_limit = 128M/memory_limit = -1/g' /etc/php.ini && \
    sed -i 's/max_input_time = 60/max_input_time = 3600/g' /etc/php.ini && \
    sed -i 's/;max_input_nesting_level = 64/max_input_nesting_level = 10000/g' /etc/php.ini && \
    sed -i 's/; max_input_vars = 1000/max_input_vars = 100000/g' /etc/php.ini && \
    sed -i 's/default_socket_timeout = 60/default_socket_timeout = 360/g' /etc/php.ini && \
    sed -i 's/max_execution_time = 30/max_execution_time = 3600/g' /etc/php.ini

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php && \
    mv composer.phar /usr/local/bin/composer

# Install Java
RUN mkdir -p /opt && cd /opt && \
    wget --no-cookies --no-check-certificate --header "Cookie: gpw_e24=http%3A%2F%2Fwww.oracle.com%2F; oraclelicense=accept-securebackup-cookie" "https://github.com/frekele/oracle-java/releases/download/8u212-b10/jdk-8u212-linux-x64.tar.gz" && \
    tar -xvf jdk-8u212-linux-x64.tar.gz && \
    rm -f jdk-8u212-linux-x64.tar.gz && \
    alternatives --install /usr/bin/java java /opt/jdk1.8.0_212/bin/java 2 && \
    alternatives --install /usr/bin/jar jar /opt/jdk1.8.0_212/bin/jar 2 && \
    alternatives --install /usr/bin/javac javac /opt/jdk1.8.0_212/bin/javac 2 && \
    alternatives --set jar /opt/jdk1.8.0_212/bin/jar && \
    alternatives --set javac /opt/jdk1.8.0_212/bin/javac && \
    echo 'apache ALL = NOPASSWD: /opt/jdk1.8.0_212/bin/java, /usr/bin/ssh, /usr/bin/java, /bin/kill' >> /etc/sudoers

# Set Java environment variables
ENV JAVA_HOME=/opt/jdk1.8.0_212 \
    JRE_HOME=/opt/jdk1.8.0_212/jre \
    PATH=$PATH:/opt/jdk1.8.0_212/bin:/opt/jdk1.8.0_212/jre/bin

# Configure Apache
RUN mkdir -p /usr/gm/public
COPY ./gm.conf /etc/httpd/conf.d/gm.conf

# Copy iResponse application
COPY ./iresponse /usr/gm

# Set permissions
# Update this section in your Dockerfile to ensure proper permissions
RUN chown -R apache:apache /usr/gm && \
    chmod -R 755 /usr/gm/public && \
    chmod +x /usr/gm/app/api/lib/* && \
    chown -R apache:apache /usr/gm/storage/logs && \
    chown -R apache:apache /usr/gm/storage/* && \
    chown -R apache:apache /usr/gm/public/*

# Copy iresponse.jar and run it to generate license
COPY ./iresponse.jar /usr/gm/app/api/lib/iresponse.jar
RUN cd /usr/gm/app/api/lib && \
    java -jar iresponse.jar || true && \
    chown -R apache:apache .lic || true

# Disable SELinux - removed setsebool commands as they're not needed in Docker
RUN echo "SELINUX=disabled" > /etc/selinux/config

# Setup cron jobs
COPY ./cron.sh /usr/local/bin/cron.sh
RUN chmod +x /usr/local/bin/cron.sh && \
    mkdir -p /var/spool/cron && \
    echo "0 * * * * java -Dfile.encoding=UTF8 -jar /usr/gm/app/api/iresponse_services.jar eyJ1c2VyLWlkIjoxLCJlbmRwb2ludCI6IlNlcnZlcnMiLCJhY3Rpb24iOiJjaGVja1NlcnZlcnNDb25uZWN0aXZpdHkiLCJwYXJhbWV0ZXJzIjpbXX0=" >> /var/spool/cron/root && \
    echo "*/15 * * * * java -Dfile.encoding=UTF8 -jar /usr/gm/app/api/iresponse_services.jar eyJ1c2VyLWlkIjoxLCJlbmRwb2ludCI6IkFmZmlsaWF0ZSIsImFjdGlvbiI6ImdldENvbnZlcnNpb25zIiwicGFyYW1ldGVycyI6eyJhZmZpbGlhdGUtbmV0d29ya3MtaWRzIjpbXSwicGVyaW9kIjoidGhpcy1tb250aCJ9fQ==" >> /var/spool/cron/root && \
    echo "0 */4 * * * java -Dfile.encoding=UTF8 -jar /usr/gm/app/api/iresponse_services.jar eyJ1c2VyLWlkIjoxLCJlbmRwb2ludCI6IlRvb2xzIiwiYWN0aW9uIjoiY29sbGVjdExlYWRlcnMiLCJwYXJhbWV0ZXJzIjp7InBlcmlvZCI6InRvZGF5In19" >> /var/spool/cron/root

# Expose ports
EXPOSE 80
# Ensure the final working directory is the main apache directory
WORKDIR /usr/gm

# Start services
CMD ["/usr/local/bin/cron.sh"]
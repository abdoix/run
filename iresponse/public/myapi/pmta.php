<?php



$id_server = $_POST['idserv'];
$pmta_version =  $_POST['idpmta'];

if (!ctype_digit($id_server))
{
	exit("Error 403");
}



$dbconn = pg_connect("host=localhost dbname=ir_system user=admin password=95ed4e7a3b197c454559835a5f75a") or die("Could not connect to database");

$result = pg_query("SELECT main_ip,ssh_username,ssh_password FROM mta_servers WHERE id=".$id_server);

if ($row = pg_fetch_assoc($result)) {
    $main_ip = $row['main_ip'];
    $ssh_username = $row['ssh_username'];
    $ssh_password = $row['ssh_password'];
}
pg_close($dbconn);



$path_pmta = "/usr/iresponse/assets/pmta/rpms/";
$output_js = "<br> Cracking PMTA (".pmta45.") <br>";
$output_js .= transfer_file($main_ip,$ssh_username,$ssh_password,$path_pmta . $pmta_version. "/usr.zip","/tmp/usr.zip");

$commands = ["sudo service pmta stop",
			"sudo service pmtahttp stop",
			"chmod 755 /tmp/usr.zip",
			"unzip -o /tmp/usr.zip -d /tmp/",
			"cp -rvf /tmp/usr/sbin/* /usr/sbin/",
			"cp -f /tmp/license /etc/pmta/",
			"chmod 777 /usr/sbin/pmta",
			"chmod 777 /usr/sbin/pmtad",
			"chmod 777 /usr/sbin/pmtahttpd",
			"sudo service pmta restart",
			"sudo service pmtahttp restart",
			"sudo rm -f /tmp/usr.zip",
			"sudo rm -f /tmp/license",
			"rm -rf /tmp/usr"];

$output_js .= ssh_exec($main_ip,$ssh_username,$ssh_password,$commands);
echo $output_js;

function ssh_exec($ip, $username, $password, $commands) {
    $connection = ssh2_connect($ip, 22);
    if (!$connection) {
        return "Failed to connect to $ip.";
    }
    if (!ssh2_auth_password($connection, $username, $password)) {
        return "Failed to authenticate with $ip.";
    }
    $output = '';
    foreach ($commands as $command) {
        $stream = ssh2_exec($connection, $command);
        if (!$stream) {
            return "Failed to execute command on $ip.";
        }
        stream_set_blocking($stream, true);
        $stream_out = ssh2_fetch_stream($stream, SSH2_STREAM_STDIO);
        $output .= "<br>". stream_get_contents($stream_out);
        fclose($stream);
    }
    return $output;
}



function transfer_file($ip, $username, $password, $from_path, $to_path) {
    $connection = ssh2_connect($ip, 22);
    if (!$connection) {
        return "Failed to connect to $ip.";
    }
    if (!ssh2_auth_password($connection, $username, $password)) {
        return "Failed to authenticate with $ip.";
    }
    $sftp = ssh2_sftp($connection);
    $remote_file = "ssh2.sftp://$sftp$to_path";
    $local_file = $from_path;
    if (!copy($local_file, $remote_file)) {
        $error_message = error_get_last();
        return "File transfer failed: " . $error_message['message'];
    }
    if (!file_exists($remote_file)) {
        return "File transfer successful, but the file does not exist at $remote_file.";
    }
    return "File transfer successful.";
}

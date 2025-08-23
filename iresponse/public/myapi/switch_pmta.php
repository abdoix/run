<?php
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    exit('Error 403');
}
$version= $_POST['pmtaversion'];	

$source_path = '/usr/iresponse/assets/pmta/rpms/'.$version.'/pmta64.rpm';
$destination_path = '/usr/iresponse/assets/pmta/rpms/pmta64.rpm';

// Check if the file exists in the destination path
if (file_exists($destination_path)) {
    // Remove the file from the destination path
    unlink($destination_path);
}

// Copy the file from the source path to the destination path
if (copy($source_path, $destination_path)) {
    echo "File.  ".$version .'';
    
} else {
    echo "Error copying file.";
}
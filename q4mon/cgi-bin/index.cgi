#!/usr/bin/perl

use strict;
use warnings;
 
use CGI;


my $q = CGI->new;
print $q->header;

my $html = <<'EOF';
<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0 Transitional//EN">
<html>
<head>
<title>Your Page Title</title>
<link href="./css/q4mon-default.css" rel="stylesheet" type="text/css">
<meta http-equiv="REFRESH" content="0;url=./q4mon-browser.pl">
</HEAD>
<BODY onLoad="location.href='q4mon-browser.pl';">
<font color="#FFFFFF">You should have already been redirected. <a href="./q4mon-browser.pl">Click here for Q4mon</a>.</\
font>
</BODY>
</HTML>
EOF

print $html;

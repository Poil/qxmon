#!/usr/bin/perl
require "./q3mon_includes/q3mon-functions.pl";
require "./q3mon-config.pl";

use CGI;
my $cgi=new CGI;
# Retreive passed variables
our $q_gnname = h(scalar $cgi->param('q_gnname'));
our $q_func = h(scalar $cgi->param('q_func'));

$! = 1;
print "Content-type: text/html\n\n";

print qq!
    <HTML>
    <HEAD>
    <TITLE>QX| Q3MON - Quake 3 Server Browser and Monitor</TITLE>
    <link href="$stylesheet" rel="stylesheet" type="text/css">
    <meta name="description" content="Quake 3 Server Browser and Game Monitor">
    <meta name="Keywords" CONTENT="q3mon, q3, quake 3, server monitor, game browser">
    <meta name="robots" content="ALL">
    <meta name="rating" content="General">
    <meta name="revisit-after" content="1 day">
    <meta name="classification" content="Entertainment">
    
    <script type="text/javascript" src="/q3mon/js_functions.js"></script>
    <script src="http://www.google-analytics.com/urchin.js" type="text/javascript">
    </script>
    <script type="text/javascript">
        _uacct = "UA-72337-2";
        urchinTracker();
    </script>
    </HEAD>
    !;

    if($q_func) {
	print qq!<BODY onLoad="document.genname.textbox.focus()" style="background-image:none;background-color:#370400;">!;
    } else {
	print qq!<BODY style="background-image:none;background-color:#370400;">!;
    }
    
print qq!
    <form method="GET" action="q3mon-nm.pl" name="genname">
    <div align="center" style="padding:5px;">
    !;

if ($q_gnname) {
    $gnname_formatted=&getcolors("$q_gnname");
    print qq!<strong style="font-size:15px;">$gnname_formatted</strong>!;
} else {
    print qq!&nbsp;!;
}

print qq!
    <br><br>
    <input name="q_gnname" type="text" class="formobj" size="50" value="$q_gnname" id="textbox">
    <input type="Submit" name="q_func" value="Generate" class="formobj">
    </div>
    </form>
    </BODY>
    </HTML>!;

exit;
# End of the main program

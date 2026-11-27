#!/usr/bin/perl

require "/usr/lib/cgi-bin/q4mon/config.pl";
#require "c:\www\q4mon\config.pl"; # Windows example

# Is $browser_cache set?
unless ($browser_cache) {
    print "Error:\n\nYou must set a \$browser_cache file in config.pl\n";
    exit;
}

# Is qstat set and found?
unless ($QstatPath && -e $QstatPath) {
    print "Error:\n\nCant find qstat.  Please set an absolute path for \$QstatPath in config.pl\n";
    exit;
}

# Run qstat and dump query results to temp cache file
print "Querying master server and attempting to write temp cache ${browser_cache}_temp. This may take some time ... ";
system("$QstatPath -timeout 240 -htmlmode -carets -nh -cn -tsw -u -R -P -q4m q4master.idsoftware.com -raw ,, -of ${browser_cache}_temp");

if ($? == 0) {
	# Move temp cache to $browser_cache.
	print "done!\nAttempting to move temp cache file ... ";
	if (-e "$browser_cache"."_temp") {
		rename "${browser_cache}_temp", "$browser_cache" or die "Can't move file: $!\n";
	}
	print "done!\n";
} else {
	print "Error!\n";
}
# Done!

exit;

#!/usr/bin/perl

require "/usr/lib/cgi-bin/q3mon/q3mon-config.pl";
#require "c|www\q3mon\q3mon-config.pl"; # Windows example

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

# Run qstat for each protocol and dump query results to temp cache files
print "Querying master server and attempting to write temp cache ${browser_cache}_temp. This may take some time ... ";
system("$QstatPath -timeout 120 -htmlmode -carets -cn -tsw -u -R -P -q3m,68 master.quake3.fr -raw ,, -of ${browser_cache}_68");
system("$QstatPath -timeout 120 -htmlmode -carets -cn -tsw -u -R -P -q3m,67 master.quake3.fr -raw ,, -of ${browser_cache}_67");
system("$QstatPath -timeout 120 -htmlmode -carets -cn -tsw -u -R -P -q3m,66 master.quake3.fr -raw ,, -of ${browser_cache}_66");
system("$QstatPath -timeout 120 -htmlmode -carets -cn -tsw -u -R -P -q3m,48 master.quake3.fr -raw ,, -of ${browser_cache}_48");
system("$QstatPath -timeout 120 -htmlmode -carets -cn -tsw -u -R -P -q3m,45 master.quake3.fr -raw ,, -of ${browser_cache}_45");
system("$QstatPath -timeout 120 -htmlmode -carets -cn -tsw -u -R -P -q3m,43 master.quake3.fr -raw ,, -of ${browser_cache}_43");

# Merge cache files
open(68, "${browser_cache}_68") || die "Error opening ${browser_cache}_68: $!";
open(67, "${browser_cache}_67") || die "Error opening ${browser_cache}_67: $!";
open(66, "${browser_cache}_66") || die "Error opening ${browser_cache}_66: $!";
open(48, "${browser_cache}_48") || die "Error opening ${browser_cache}_48: $!";
open(45, "${browser_cache}_45") || die "Error opening ${browser_cache}_45: $!";
open(43, "${browser_cache}_43") || die "Error opening ${browser_cache}_43: $!";
@cache_68 = (<68>);
@cache_67 = (<67>);
@cache_66 = (<66>);
@cache_48 = (<48>);
@cache_45 = (<45>);
@cache_43 = (<43>);
@merged_list = (@cache_68, @cache_67, @cache_66, @cache_48, @cache_45, @cache_43);
close(68, 67, 66, 48, 45, 43);

$total_servers="0";
foreach (@merged_list) {
    chomp;
    if (!$skip) {
	if ((@_ = split(/,,/,$_)) && $_[0] eq "Q3M") {
	    $total_servers=$total_servers + $_[2];
	    $skip=1;
	    next;
	} else {
	    push (@temp_serverlist, $_);
	}
    } else {
	$skip=0;
	next;
    }
} 

# Write Final array to the temp cache file (named FINAL)
open (FINAL,">$browser_cache"."_temp") || die("Cannot Open File $browser_cache"."_temp");
unshift(@temp_serverlist, "Q3M,,monster.idsofware.com,,$total_servers\n");
foreach (@temp_serverlist) {
    print FINAL "$_\n";
}
close(FINAL);

# Move temp cache to $browser_cache.
print "done!\nAttempting to move temp cache file ... ";
if (-e "$browser_cache"."_temp") {
    rename "${browser_cache}_temp", "$browser_cache" or die "Can't move file: $!\n";
}

# Done!
print "done!\n";

exit;

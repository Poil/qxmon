#!/usr/bin/perl
require "./q3mon_includes/q3mon-functions.pl";
require "./q3mon-config.pl";

use CGI;

$DEBUG="0";

if ($use_geoip) {
    require "./q3mon_includes/geoip.pl";

    $gi = Geo::IP->new(GEOIP_STANDARD);
    if (-e $geoip_city_dat) {
        $gi2 = Geo::IP->open("$geoip_city_dat", GEOIP_STANDARD);
    } else {
        $gi2 = "";
    }
    if (-e $geoip_isp_dat) {
        $gi3 = Geo::IP->open("$geoip_isp_dat", GEOIP_STANDARD);
    } else {
        $gi3 = "";
    }
}

########## COOKIES ############
$cookie_expire = gmtime(time()+365*24*3600)." GMT";

my(%cookies) = &getCookies();
@favorites=split(/,/,h($cookies{q3favs}));
$favorites[0] =~ s/^null:://;

$instantconnect=h($cookies{q3instantconnect});

my $fav_count=0;
foreach (split(/::/,$favorites[0])) {
    $fav_count++;
}
##############################
# Supported Mods for displaying team players
@supported_team_mods=('osp','NoGhost','Damned','excessiveplus','cpma');

##############################

my $cgi=new CGI;
print $cgi->header();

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

    </HEAD>
    <BODY onLoad=\"MM_preloadImages('$ImageURL/buttons/join_server_mover.gif')\">
    <form name="cookienfo" action=""><input type="hidden" name="favorites" value="$favorites[0]"></form>
    <center>
    <table border="0" cellpadding="0" cellspacing="0" class="maintabletitle">
    <tr><td align="left">
    !;

if (-e "./q3mon-browser.pl") {
    print "- <a href=\"q3mon-browser.pl\">go to server browser</a> -";
} else {
    print '&nbsp;';
}

    print qq!
    </td>
    <td align="right" valign="bottom" style="padding-right: 5px">Q3MON : SERVER SPY</td></tr>
    </table>
    <table border="0" class="maintable"><tr><td align="center">
    !;

if ($MaxGets){
    $Result = &ReadParse;
}

if ($Result) {
    if ($in{'quake3servers'} ne "") {
	@Value = split(/,/, $in{'quake3servers'});
    } else { 
	@Value = split(/,/, $in); 
    }

    @quake3servers='';
    foreach (@Value) { 
	push(@quake3servers, $_); 
    }
    shift(@quake3servers);

    # Have custom servers been passed
    $iscustom = 1;
}

# Set server count to 0
$server_count = "0";

# Do this loop for each server
foreach (@quake3servers) {
    if ($iscustom && $server_count >= $MaxGets){
      goto LOOPEND; 
    }
    
    # Reset default values
    ($g_gametype,$g_needpass,$pure,$sv_punkbuster,$PingTotal,$PingAvg,$administrator,$url,$location,$os,$spectators,$teamdamage,$autobalance,$shuffle,$allowvoting,$weaponstay,$gamename,$score_red,$score_blue,$g_timeleft)="";
    ($bot_minplayers,$timelimit,$fraglimit,$capturelimit,$tourneylimit,$dmflags)="0";
    ($sv_currplayers,$sv_maxclients,$sv_privateclients,$sv_pubslots)="0";

    # Run qstat and split results into 3 groups
    @_ = map { h($_) } split(/\n/,`$QstatPath -R -P -carets -cn -tsw -q3s @{[qsafe($_)]} -raw ,,`);
    $GeneralLine = shift(@_);
    $RulesLine = shift(@_);
    @PlayerLines = @_;
    
    # Split general and rules info into seperate variables
    @General = split(/,,/,$GeneralLine);
    # Format server ip:port for anchor name
    $Trafurl = $General[1];
    $Trafurl =~ s/\.//g;
    $Trafurl =~ s/\://g;
    
    # Is this a favorite server?
    my $favfound=0;
    for (split(/::/, $favorites[0])) {
        if ($General[1] eq "$_") {
            $favfound=1;
            last;
        }
    }
    
    # Does this server have stats or player loads set in config?
    my $server_stats_url="";
    my $player_loads_url="";
    foreach (keys %server_stats) {
        if ($_ eq "$Trafurl") {
            # Place stat url in $server_stats_url
            $server_stats_url=$server_stats{$_};
            last;
        }
    }
    foreach (keys %player_loads) {
        if ($_ eq "$Trafurl") {
            # Place player loads url in $player_loads_url
            $player_loads_url=$player_loads{$_};
            last;
        }
    }

    for (split ',,', $RulesLine) {
        # split each value on '='
	if (($var_name, $var_value) = split /=/) {
	    $var_name =~ tr/A-Z/a-z/;
	    $var_name =~ s/^\.//;
	    next unless qx_rule_ok($var_name);
	    ${$var_name} = $var_value; # create a variable with the name given
	    #What info can we play with?:
	    if ($DEBUG) {    
	      debug: print "<font color=ffffff>",$var_name, " = ", $var_value,"</font><br>";
	    }
	}
    }
    
    # Check to see if the server is not responding
    if ($General[2] eq 'DOWN') {
	print qq!
	    <table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-bottom: 1px solid #610000"> 
	    <tr><td align="center">
	    <table><tr align="center">
	    <th><a name="$Trafurl">$_ - APPEARS TO BE DOWN</a><br>!;
	
	# Display player loads link if exists
        if ($player_loads_url) {
            print qq!<a href="$player_loads_url">Player Loads</a><br>!;
        }

	if (-e "./q3mon-browser.pl") {
	    if ($favfound) {
		print qq!<div align="center"><span style="color:#FFA931;font-weight:bold;">*</span> <a href="javascript: removeFromCookieSpy('q3favs','$General[1]','$cookie_expire','$cookie_path','$cookie_domain')">Remove from Favorites</a> <span style="color:#FFA931;font-weight:bold;">*</span></div>!;
	    }
	}
	
	print qq!</th>
	    </tr></table>
	    </td></tr> 
	    </table>
	    !;
	next;
    }
    
    # Format some results to readable text
    if ($timelimit == 0) { 
	$timelimit = 'None'; 
    }
    if ($fraglimit == 0) { 
	$fraglimit = 'None'; 
    }
    if ($capturelimit == 0) {
	$capturelimit = 'None';
    }
    if ($sv_allowdownload == 0) {
	$sv_allowdownload = 'No';
    } else {
	$sv_allowdownload = 'Yes';
    }
    if ($bot_minplayers == 0) {
	$bot_minplayers = 'None';
    }
    if ($g_needpass == 0) {
	$g_needpass = 'No';
    } else {
	$g_needpass = 'Yes';
    }

    if (defined $pure) {
	if ($pure == 0) {
	    $pure = 'No';
	} else {
	    $pure = 'Yes';
	}
    }

    if ($sv_punkbuster == 0) {
	$sv_punkbuster = 'Disabled';
    } else {
	$sv_punkbuster = 'Enabled';
    }

    if ($g_gametype eq "0") {
	$g_gametype = 'DM';
    } elsif ($g_gametype == 1) {
	$g_gametype = 'Tourney';
    } elsif ($g_gametype == 3) {
	$g_gametype = 'TDM';
    } elsif ($g_gametype == 4) {
	$g_gametype = 'CTF';
    } elsif (!$g_gametype) {
	$g_gametype = "Unknown";
    }
    
    # Should this server display team scores (if available)
    if ((defined $players_red || defined $players_blue)) {
        $show_teamscores=0;
        foreach (@supported_team_mods) {
            if (($_ =~ /^$gamename$/i) && ($g_gametype ne "DM" && $g_gametype ne "Tourney")) {
                $show_teamscores=1;
                last;
            }
        }
    }
    
    $os = &formatos("$version");
    if ($os eq "win"){
	$os = "<img src=\"$ImageURL\/osmask_windows.gif\" alt=\"Windows\">";
    } elsif ($os eq "linux") {
	$os = "<img src=\"$ImageURL\/osmask_linux.gif\" alt=\"Linux \/ UNIX\">";
    } else {
	$os = "&nbsp;";
    }

    if ($sv_floodprotect) {
	$sv_floodprotect = "On";
    } else {
	$sv_floodprotect = "Off";
    }

    if (!$sv_maxping) {
	$sv_maxping = "None";
    }

    if (!$sv_minping) {
	$sv_minping = "None";
    }
    
    if (!$sv_maxrate) {
	$sv_maxrate = "No Limit";
    }

    if ($autobalance) {
	$autobalance = "Yes";
    } else {
	$autobalance = "No";
    }

    if ($shuffle) {
	$shuffle = "On";
    } else {
	$shuffle = "Off";
    }

    if ($allowvoting) {
	$allowvoting = "Allowed";
    } else {
	$allowvoting = "Disabled";
    }

    if ($weaponstay) {
	$weaponstay = "Yes";
    } else {
	$weaponstay = "No";
    }
    
    $map = "\L$General[3]";
    $map =~ s/.map$//;
    
    # Set map image to use based on query results
    $mapimg = &getmapimg("$map");

    # Send ServerName to color formating function
    $General[2] = &getcolors("$General[2]");

    if ($use_geoip) {
	# Get the country name
	@gin = split(/:/, $General[1]);
	$server_country = $gi->country_name_by_name("$gin[0]");	

	# Get the City and region
	if ($gi2) {
	    $record = $gi2->record_by_addr("$gin[0]");
	    
	    if ($record) {
		$server_region = $record->region;
		$server_city = $record->city;
	    } else {
		$server_region = "";
		$server_city = "";
	    }
	    # Format region with ', region' if region is non-numeric
	    # This is done so that we can have ex: Houton, TX later.
	    if (!$server_region || $server_region =~ /[0-9]/g) {
		$server_region = "";
	    } else {
		$server_region = ", $server_region";
	    }
	}

        # Get ISP
	if ($gi3) {
	    $server_isp = $gi3->org_by_name("$gin[0]");
	}

	# Get the country flag
	$flag = &getgiflag($General[1]);
    }
	# Output HTML
	print qq!
	    <br>
	    <a name="$Trafurl"></a>
		<table class="servertable">
		<tr>
		<td align="center" class="serverinfotable">
		<div align="left">
		<table border="0" class="servernametable"><tr align="center"><td>
		<b>$General[2]</b>
		</td></tr></table></div>
		<br>
		!;

    print qq!
	<div align="right">
	<table border="0" cellpadding="0" cellspacing="0">
	<tr>
	<td valign="top">
	<table cellpadding="0" cellspacing="0" border="0" class="serverrulestableicons" style="margin-top:20px;width:100%;">!;

    if ($favfound) {
        print "<tr><td align=\"center\" style=\"padding:5px;\"><img src=\"$ImageURL/misc_icons/favs.gif\" alt=\"Favorite\"></td></tr></table>\n";
    } else {
        print "<tr><td align=\"center\" style=\"padding:5px;\"><img src=\"$ImageURL/misc_icons/favs_off.gif\" alt=\"Not a Favorite\"></td></tr></table>\n";
    }

    print qq!
	<table cellpadding="0" cellspacing="0" border="0" class="serverrulestableicons" style="margin-top:15px">
	!;

    if ($use_geoip) {
	print "<tr><td align=\"center\" style=\"padding:2px;\">$flag</td></tr>";
    }
    
    if ($os) {print "<tr><td align=\"center\" style=\"padding:2px;\">$os</td></tr>";}
    print "<tr><td style=\"padding:0px\">&nbsp;</td></tr>";

    if ($g_needpass eq "Yes") {
	print "<tr><td align=\"center\" style=\"padding:2px;\"><img src=\"$ImageURL/browser_icons/browser_locked.gif\" alt=\"Locked\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding:2px;\"><img src=\"$ImageURL/browser_icons/browser_locked_off.gif\" alt=\"Not Locked\"></td></tr>\n";
    }

    if ($sv_punkbuster eq "Enabled") {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/browser_icons/browser_pb.gif\" alt=\"Punkbuster On\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/browser_icons/browser_pb_off.gif\" alt=\"Punkbuster Off\"></td></tr>\n";
    }

    print qq!</table>
	</td>
	<td class="serverrulestable">
	<b>IP:</b> $General[1] / $General[6]ms<br>
	!;
    if ($use_geoip && $server_country) {
	print "<b>Country:</b> $server_country<br>";
    }
    if ($server_city || $server_region) {
        print "<b>Location:</b> ${server_city}${server_region}</br>";
    }
    if ($server_isp) {print "<b>ISP:</b> $server_isp<br />"}
    if ($url) {
	$url =~ s/<(([^ >]|\n)*)>//g;
	$url =~ s/^.*http:\/\///;
	print "<b>URL:</b> <a href=\"http://$url\" target=\"_blank\">$url</a><br>";
    }
    
    if ($administrator) {print "<b>Admin:</b> $administrator<br>";}
    # Get formatted version
    $version=&formatversion("$version");

    print qq!
	<br>
	<b>Protocol|Version:</b> $protocol|$version<br>!;

    if (defined $pure) {
	print "<b>Pure Server:</b> $pure<br>";
    }
    
    print qq!
	<b>PunkBuster:</b> $sv_punkbuster<br>
	<b>Password Protected:</b> $g_needpass<br>
	!;

    $sv_pubslots = $General[4] - $sv_privateclients;
    if ($sv_privateclients) {
	print "<b>MaxPlayers:</b> $sv_pubslots <i>public</i> + $sv_privateclients <i>private</i><br>";
    } else {
	print "<b>MaxPlayers:</b> $sv_pubslots <i>public</i><br>";
    }
    # If !gamename set value to 'none'
    if (!$gamename || $gamename =~ /^baseq3$/i) {
	$gamename = 'None';
    }
    
    print qq!
	<b>Bot MinPlayers:</b> $bot_minplayers<br><br>
	<table width="100%" border="0" cellspacing="0" cellpadding="0">
      <tr>
      <td valign="top">!;

    if ($gamename ne "None") {
	my $server_mod_url=&getmodurl("$gamename");
	
	if ($server_mod_url) {
	    print "<b>Mod:</b> <a href=\"$server_mod_url\" target=\"_blank\"><font color=\"$browser_modcolor\">$gamename</font></a>";
	} else {
	    print "<b>Mod:</b> <font color=\"$browser_modcolor\">$gamename</font>";
	}
    } else {
	print qq!<b>Mod:</b> $gamename!;
    }

    if (defined $mod_build) {
        print " ($mod_build)<br>\n";
    } else {
        print "<br>\n";
    }
    
    print qq!<b>GameType:</b> $g_gametype<br>
	<b>Time Limit:</b> $timelimit<br>!;

    if ($g_timeleft) {
	print "<b>Time Left:</b> $g_timeleft<br>";
    }
	
    print qq!<b>Frag Limit:</b> $fraglimit<br>
	<b>Cap Limit:</b> $capturelimit
	</td><td valign="top">
	<b>Max Rate:</b> $sv_maxrate<br>
	<b>Allow Download:</b> $sv_allowdownload<br>
	<b>Flood Protect:</b> $sv_floodprotect<br>
	<b>dmflags:</b> $dmflags<br>!;

    if (defined $g_delag) {
        print qq!<b>Delag:</b> $g_delag<br>!;
    }

    print qq!
	</td></tr><tr><td>&nbsp;</td><td>&nbsp;</td></tr>
	<tr><td valign="top">
	<b>Max Ping:</b> $sv_maxping
	</td><td valign="top">
	<b>Min Ping:</b> $sv_minping
	</td></tr></table><br>
	!;


    if (-e "./q3mon-browser.pl" && $protocol) {
	if ($favfound) {
	    print qq!<div align="center"><span style="color:#000000;font-weight:bold;">*</span> <a href="javascript: removeFromCookieSpy('q3favs','$General[1]','$cookie_expire','$cookie_path','$cookie_domain')">Remove from Favorites</a> <span style="color:#000000;font-weight:bold;">*</span></div>!;
	} else {
	    print qq!<div align="center"><span style="color:#FFA931;font-weight:bold;">*</span> <a href="javascript: setCookieSpy('q3favs','$General[1]','$cookie_expire','$cookie_path','$cookie_domain')">Add To Favorites</a> <span style="color:#FFA931;font-weight:bold;">*</span></div>!;
	}
    }
    
    if ($server_stats_url || $player_loads_url) {
	print qq!<table border="0" cellpadding="0" cellspacing="0" style="width:100%"><tr>!;
	
        # Display stats link if exists
        if ($server_stats_url) {
            print qq!<td align="center"><a href="$server_stats_url">Server Stats</a></td>!;
        }
	
        # Display player loads link if exists
        if ($player_loads_url) {
            print qq!<td align="center"><a href="$player_loads_url">Player Loads</a></td>!;
        }
	
	print qq!</tr></table>!;
    }
    
    print qq!</td></tr></table></div>
	<br>
	<img src="$mapimg" width="230" height="158" alt="$map" class="mapimg"><br>
	CURRENT MAP<br><b>$map</b>
	<br></td>
	<td width="10" valign="top">&nbsp;</td>
	<td valign="top"><div align="left" style="padding-left:5px;">
	!;

    for ($i=0;$i < $sv_pubslots;$i++) {
	if ($i < $General[5]) {
	    print qq!<img src="$ImageURL\/misc_icons\/friend_off.gif">!;
	} else {
	    print qq!<img src="$ImageURL\/misc_icons\/friend_on.gif">!;
	}
    }
    
    print qq!</div>
	    <table border="0" cellspacing="0" cellpadding="0" class="playertable">
	    <tr align="center">
	    <td width="450" class="playertableheader" align="left"><b>Name</b></td>
	    <td width="30" class="playertableheader"><b>Ping</b></td>
	    <td width="30" class="playertableheader"><b>Frags</b></td>
	    </tr>
	    !;

    # Check to see if there's more than 0 players
    if ($General[5] == 0) {
	print qq!
	    <tr align="center"><td colspan="4" style="height:50px;">No Players</td></tr>
	    !;
    } else {
	# Add team color to playerline array

	$slot_count=1;

	@Team_Red = ();
	@Team_Blue = ();
	@Spectators = ();

	foreach (@PlayerLines) {
	    if ($DEBUG) {
	      debug:print "<font color=cccccc>$_</font><br>";
	    }

	    $team_found=0;
	    $temp_player="$_";
	    
	    if ($show_teamscores) {
		# Is this player on red team?
		foreach (split(/ /,$players_red)) {
		    if ($slot_count == $_) {
			$team_found=1;
			push(@Team_Red, $temp_player);
			last;
		    }
		    next;
		}
		# Is this player on blue team?
		foreach (split(/ /,$players_blue)) {
		    if ($slot_count == $_) {
			$team_found=1;
			push(@Team_Blue, $temp_player);
			last;
		    }
		}
		
		# Is this player in spec?
		if (!$team_found) {
		    push(@Spectators, $temp_player);
		}
		
		$slot_count++;
		
		#Sort the blue players by frags
		foreach $I (0 .. $#Team_Blue) {
		    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $Team_Blue[$I]);
		    $Frags[$I] = $Frags[$I] . ".$I.blue";
		}
		@Name = ();
		@Address = ();
		@TheRest = ();
		@SortedFrags = sort {$b <=> $a} @Frags;
		@Frags = ();
		@SortedPlayerLinesBlue = ();
		foreach $I (0 .. $#SortedFrags) {
		    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
		    push (@SortedPlayerLinesBlue, $Team_Blue[$Index].",,$Team");
		}
		
		#Sort the red players by frags
		foreach $I (0 .. $#Team_Red) {
		    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $Team_Red[$I]);
		    $Frags[$I] = $Frags[$I] . ".$I.red";
		}
		@Name = ();
		@Address = ();
		@TheRest = ();
		@SortedFrags = sort {$b <=> $a} @Frags;
		@Frags = ();
		@SortedPlayerLinesRed = ();
		foreach $I (0 .. $#SortedFrags) {
		    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
		    push (@SortedPlayerLinesRed, $Team_Red[$Index].",,$Team");
		}
		
		#Sort the Spectators
		foreach $I (0 .. $#Spectators) {
		    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $Spectators[$I]);
		    $Frags[$I] = $Frags[$I] . ".$I.spec";
		}
		@Name = ();
		@Address = ();
		@TheRest = ();
		@SortedFrags = sort {$b <=> $a} @Frags;
		@Frags = ();
		@SortedPlayerLinesSpec = ();
		foreach $I (0 .. $#SortedFrags) {
		    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
		    push (@SortedPlayerLinesSpec, $Spectators[$Index].",,$Team");
		}
		
		# Merge the two sorted team player arrays
		if ($score_red > $score_blue) {
		    @SortedPlayerLines = (@SortedPlayerLinesRed,@SortedPlayerLinesBlue,@SortedPlayerLinesSpec);
		} else {
		    @SortedPlayerLines = (@SortedPlayerLinesBlue,@SortedPlayerLinesRed,@SortedPlayerLinesSpec);
		}
		
	    } else {
		#Sort the players by frags
		foreach $I (0 .. $#PlayerLines) {
		    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $PlayerLines[$I]);
		    $Frags[$I] = $Frags[$I] . ".$I.none";
		}
		@Name = ();
		@Address = ();
		@TheRest = ();
		@SortedFrags = sort {$b <=> $a} @Frags;
		@Frags = ();
		@SortedPlayerLines = ();
		foreach $I (0 .. $#SortedFrags) {
		    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
		    push (@SortedPlayerLines, $PlayerLines[$Index].",,$Team");
		}
	    }
	}

	# Ouput the player table data
	foreach (@SortedPlayerLines) {
	    @Player = split(/,,/,$_);
	    
	    # Show name/clan titles in popup
	    if ($nametitles) {
		$nametitle=$Player[0];
		$nameteam=$Player[3];
	    }
	    
	    # Give color to Playername
	    $Player[0] = &getcolors("$Player[0]","$gamename");
	    
	    # Add each players ping for avg calculation later
	    $PingTotal = $PingTotal + $Player[2];
	    
	    # Output a table row for each player

	    if ($Player[3] eq "red") {
		print qq!
		    <tr bgcolor="$background_row_red" onMouseover="this.style.backgroundColor=\'$highlight_row_red\'" onMouseout="this.style.backgroundColor=\'$background_row_red\'" style="font-size: 12px;">!;
	    } elsif ($Player[3] eq "blue") {
		print qq!
		    <tr bgcolor="$background_row_blue" onMouseover="this.style.backgroundColor=\'$highlight_row_blue\'" onMouseout="this.style.backgroundColor=\'$background_row_blue\'" style="font-size: 12px;">!;
	    } else {
		print qq!
		    <tr bgcolor="" onMouseover="this.style.backgroundColor=\'$highlight_row\'" onMouseout="this.style.backgroundColor=\'\'" style="font-size: 12px;">!;
	    }

	    print qq!	    
		<td align="center" style="border-right: 1px solid #f0ff00;" title="$nametitle"><b>&nbsp;$Player[0]</b></td>
		<td align="center">$Player[2]</td>
		<td align="center">$Player[1]</td>
		</tr>
		!;
	}
	
	# Calculate average ping
	$PingAvg = int ($PingTotal / $General[5]);
    }
    
	print qq!
	    </table>
	    !;
    
    print qq!
	<table border="0" cellpadding="0" cellspacing="0" width="100%" style="margin-top:5px"><tr><td align="left" valign="middle">!;
	
    if ($General[5] >= $sv_pubslots) {
	print qq!<span class="totalplayers">Players: <span style="color:$server_full_color;font-weight:bold;">$General[5] / $sv_pubslots</span></span>!;
    } else {
	print qq!<span class="totalplayers">Players: $General[5] / $sv_pubslots</span>!;
    }
    
    print qq!
	    <br>!;
    
    if ($General[5] > "0") {
	if ($PingAvg == "0") {
	    print qq!
		    <span class="whitetext">Avg ping: </span><span class="pingeq0">$PingAvg</span>
		    !;
	} elsif ($PingAvg < "100") {
	    print qq!
		<span class="whitetext">Avg ping: </span><span class="pinglt100">$PingAvg</span>
		!;
	} elsif ($PingAvg > "200") {
	    print qq!
		<span class="whitetext">Avg ping: </span><span class="pinggt200">$PingAvg</span>
		!;
	} else {
	    print qq!
		<span class="whitetext">Avg ping: </span><span class="ping100to200">$PingAvg</span>
		!;
	}
    }
	
    print qq!
	</td>!;

    if (defined $score_time) {
	print qq!
	    <td align="center" valign="middle">
	    <table border="0" cellspacing="0" cellpadding="0" style="width:100%">
            <tr><td align="center" style="border:1px solid white">
	    !;
	# Display Time Remaining if we can
	if ($score_time =~ /^\d.*:.*\d$/) {
	    print qq!
		<span class="whitetext" style="font-size:10px;font-weight:bold">Time Remaining: $score_time</span>
		!;
	} else {
	    print qq!
		<span class="whitetext" style="font-size:10px;font-weight:bold">Status: $score_time</span>
		!;
	}
	print "</td></tr></table></td>\n";
    }

    if ((defined $score_red || defined $score_blue) && ($g_gametype ne "DM" && $g_gametype ne "Tourney")) {
	print qq!
	    <td align="right" valign="top"><table border="0" cellspacing="0" cellpadding="0">
	    <tr>
	    !;

	if ($g_gametype eq "TDM" && $fraglimit ne "None") {
            print qq!
                <td class="scoremax">$fraglimit</td>
                <td style="width:2px">&nbsp;</td>
                !;
        } elsif ($g_gametype eq "CTF" && $capturelimit ne "None") {
            print qq!
                <td class="scoremax">$capturelimit</td>
                <td style="width:2px">&nbsp;</td>
                !;
        }

	print qq!
	    <td class="scorered">$score_red</td>
	    <td style="width:2px">&nbsp;</td>
	    <td class="scoreblue">$score_blue</td>
	    </tr>
	    </table></td>!;
    }
    
    
    print qq!
	</tr>
	</table>!;
    
    if ($protocol) {
	# See if a server the server is online before priting the launcher form.  If a $protocol can not be queried then lets assume it is down.
	    print qq!<div align="right">
		<table border="0" cellspacing="0" cellpadding="0" style="margin-top:10px;width:100%">
		<tr>
                <td colspan="2" align="left" class="serverlayer"><div id="serverselectlayer" style="text-align:center;font-weight:bold">$General[1]</div></td>
		</tr>
		<tr>
                <td style="padding-top:5px" valign="top" align="left">
		<input name="browser_func" type="image" value="JOIN SERVER" src="$ImageURL/buttons/join_server.gif" id="joinserver_$Trafurl" onMouseOver="MM_swapImage('joinserver_$Trafurl','','$ImageURL/buttons/join_server_mover.gif',1)" onMouseOut="MM_swapImgRestore()" onClick="joinserver('spy','$General[1]','$Trafurl')"></td><td align="right" style="padding-top:5px">
		<form name="$Trafurl">
		<select name="q_launcher" class="formobj" id="q_launcher_$Trafurl">
		<option value="select" selected>Select a launcher</option>
		<option value="divider">-------------------------------</option>
		<option value="Qtracker">Qtracker - www.qtracker.com</option>
		<option value="HLSW">HLSW - www.hlsw.net</option>
		<option value="KQUERY">KQUERY - www.kquery.com</option>
		<option value="XFIRE">XFIRE - www.xfire.com</option>
		</select><br>!;
	    
	    if ($instantconnect) {
		print qq!<label><span class="greytext">Instant Connect </span><input type="checkbox" name="instantconnect" id="instantconnect_$Trafurl" checked onClick="javascript: setCookie('q3instantconnect','$cookie_expire','$cookie_path','$cookie_domain')"></label>!;
	    } else {
		print qq!<label><span class="greytext">Instant Connect </span><input type="checkbox" name="instantconnect" id="instantconnect_$Trafurl" onClick="javascript: setCookie('q3instantconnect','$cookie_expire','$cookie_path','$cookie_domain')"></label>!;
	    }
	    
	    print qq!</form></td>
		</tr>
		</table>
		</div>!;
	}
    
    print qq! <div align="center"><a href="javascript: window.location.reload();">.refresh page.</a></div>
	</td></tr></table>
	<br>
	<table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-bottom: 1px solid #610000; border-right: 0px; border-left: 0px;"> 
	<tr> 
	<td height="13" align="left"></td> 
	</tr> 
	</table>
	!;
    $server_count++;

    # Undefine vars
    ($score_red,$score_blue,$players_red,$players_blue,$score_time,$g_delag,$pure,$mod_build) = undef;
} # End of the server stats loop...
 LOOPEND:

print qq!
    <br>
    <br>
    <div align="center" style="width:80%;border-bottom:1px solid $browser_mo_highlight;color:#ffffff;">Q3mon v$qx_version</div>
    <div align="right" style="color:#ffffff">slackX : <a href="http://www.dev1ance.net/" target="_blank">http://www.dev1ance.net/</a><br>Source: <a href="https://github.com/Poil/qxmon" target="_blank">github.com/Poil/qxmon</a></div>
    </td></tr></table>
    </center>
    </BODY>
    </HTML>

!;

exit;
# End of the main program

#!/usr/bin/perl
require "./q4mon_includes/q4mon-functions.pl";
require "./config.pl";

$DEBUG=0;

use CGI;

if ($use_geoip) {
    require "./q4mon_includes/geoip.pl";
}

if ($use_geoip) {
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
@favorites=split(/,/,h($cookies{q4favs}));
$favorites[0] =~ s/^null:://;

$instantconnect=h($cookies{q4instantconnect});

my $fav_count=0;
foreach (split(/::/,$favorites[0])) {
    $fav_count++;
}
##############################
# Supported Mods for displaying team players
@supported_team_mods=('q4max');
##############################

my $cgi=new CGI;
print $cgi->header();

print qq!
    <\!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
    <HTML>
    <HEAD>
    <TITLE>QX| Q4MON - Quake 4 Server Browser and Monitor</TITLE>
    <link href="$stylesheet" rel="stylesheet" type="text/css">
    <meta name="description" content="Quake 4 Server Browser and Game Monitor">
    <meta name="Keywords" CONTENT="q4mon, q4, quake 4, server monitor, game browser">
    <meta name="robots" content="ALL">
    <meta name="rating" content="General">
    <meta name="revisit-after" content="1 day">
    <meta name="classification" content="Entertainment">

    <script type="text/javascript" src="/q4mon/js_functions.js"></script>

    </HEAD>

    <BODY onLoad=\"MM_preloadImages('$ImageURL/buttons/join_server_mover.gif')\">
    <form name="cookienfo" action=""><input type="hidden" name="favorites" value="$favorites[0]"></form>
    <center>
    !;


if (-e "./q4mon-browser.pl") {
    print qq!
	93 38
	<table border="0" cellpadding="0" cellspacing="0"><tr>
	<td style="height:93px">
	<a href="q4mon-browser.pl">
	<img src="$ImageURL/bg/return_to_browser_top.gif" border="0" alt="Return to Game Browser"></a>
	</td></tr><tr>
	<td style="height:38px;background-image:url($ImageURL/bg/return_to_browser_bottom.gif);background-repeat: no-repeat;"><div style="padding-left: 670px;padding-bottom: 20px;font-weight:bold">Q4MON : SERVER SPY</div></td></tr>
	</table>
	
!;
}

print qq!
    <br /><br />
   <table border="0" cellpadding="0" cellspacing="0" class="maintabletitle">
    <tr><td align="left">
    <table border="0" class="maintable"><tr><td align="center">
    !;

if ($MaxGets){
    $Result = &ReadParse;
}

if ($Result) {
    if ($in{'quake4servers'} ne "") {
	@Value = split(/,/, $in{'quake4servers'});
    } else { 
	@Value = split(/,/, $in); 
    }

    @quake4servers='';
    foreach (@Value) { 
	push (@quake4servers, $_); 
    }
    shift(@quake4servers);

    # Have custom servers been passed
    $iscustom = 1;
}

# Set server count to 0
$server_count = "0";

# Do this loop for each server
foreach (@quake4servers) {
    if ($iscustom && $server_count >= $MaxGets){
      goto LOOPEND; 
    }
    
    # Reset default values
    ($si_gametype,$si_usepass,$si_pure,$sv_punkbuster,$si_voicechat,$PingTotal,$PingAvg,$administrator,$url,$location,$os,$si_spectators,$si_teamdamage,$si_autobalance,$si_shuffle,$si_allowvoting,$si_weaponstay,$gamename,$score_strogg,$score_marine,$score_time,$team_score_strogg,$team_score_marine)="";
    ($si_privateplayers,$si_minplayers,$si_timelimit,$si_fraglimit,$si_capturelimit,$si_tourneylimit,$net_serverdedicated,$show_mod_mode,$si_tv_support,$ri_pubviewers)="0";
    ($si_numplayers,$si_maxplayers)="16";
    
    # Run qstat and split results into 3 groups
    @_ = map { h($_) } split(/\n/,`$QstatPath -R -P -carets -cn -tsw -q4s @{[qsafe($_)]} -raw ,,`);
      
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

	for (split ',,', $RulesLine) {
        # split each value on '='
		if (($var_name, $var_value) = split /=/) {
		    $var_name =~ tr/A-Z/a-z/;
		    $var_name =~ s/^\.//;
		    next unless qx_rule_ok($var_name);
		    ${$var_name} = $var_value; # create a variable with the name given
		    
		    # What info can we play with?:
		    if ($DEBUG) {
		      debug: print $var_name, " = ", $var_value,"<br>";
		    }
		}
	}

	# Check to see if the server is not responding
	if ($General[2] eq 'DOWN') {
		print qq!
			<table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-bottom: 1px solid #484e27"> 
			<tr><td align="center">
			<table><tr align="center">
			<th><a name="$Trafurl">$_ - APPEARS TO BE DOWN</a><br>!;

		if (-e "./q4mon-browser.pl") {
		    if ($favfound) {
			print qq!<div align="center"><span style="color:#FFA931;font-weight:bold;">*</span> <a href="javascript: removeFromCookieSpy('q4favs','$General[1]','$cookie_expire','$cookie_path','$cookie_domain')">Remove from Favorites</a> <span style="color:#FFA931;font-weight:bold;">*</span></div>!;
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

    # REMOVE THESE LINES!  (TESTING ONLY)
    #$si_gamename = 'Q4MAX 0.78';
    #$si_tv = 0;
    #$ri_maxviewers = 20;
    #$ri_privateviewers = 5;
    #$ri_numviewers = 17;
    #$ri_numprivateviewers = 3;
    

    if ($si_fraglimit == 0) { 
	$si_fraglimit = 'None'; 
    }
    if ($si_timelimit == 0) { 
	$si_timelimit = 'None'; 
    }
    if ($si_capturelimit == 0) {
	$si_capturelimit = 'None';
    }
    if ($si_tourneylimit == 0) {
	$si_tourneylimit = 'None';
    }
    if ($si_minplayers == 0) {
	$si_minplayers = 'None';
    }
    if ($si_usepass == 0) {
	$si_usepass = 'No';
    } else {
	$si_usepass = 'Yes';
    }
    if ($si_pure == 0) {
	$si_pure = 'No';
    } else {
	$si_pure = 'Yes';
    }
    if ($sv_punkbuster == 0) {
	$sv_punkbuster = 'Disabled';
    } else {
	$sv_punkbuster = 'Enabled';
    }
    if ($si_voicechat == 0) {
	$si_voicechat = 'Disabled';
    } else {
	$si_voicechat = 'Enabled'
    }
    if (!$si_gametype) {
	$si_gametype = "Unknown";
    }

    
    # Should this server display team scores (if available)
    # show_mod_mode:
    # 0 = none
    # 1 = team gameplay (/w fraglimit) ie tdm freeezetag
    # 2 = team gameplay (/w capturelimit) ie ctf ctfs
    # 2 = Non-Team play
    $show_mod_mode=0;
    foreach (@supported_team_mods) {
	if ($gamename =~ /^$_.*$/i) {
	    if (defined $players_strogg || defined $players_marine || defined $players_active) {
		if ($si_gametype eq "Team DM" || $si_gametype eq "Freezetag") {
		    $show_mod_mode=1;
		    last;
		} elsif ($si_gametype eq "CTF" || $si_gametype eq "CTFS" || $si_gametype eq "Arena CTF") {
		    $show_mod_mode=2;
		    last;
		} elsif ($si_gametype eq "DM" || $si_gametype eq "Duel" || $si_gametype eq "Tourney") {
		    $show_mod_mode=3;
		}
	    }
	}
    }
    # Does this server display Q4 TV information?
    if (defined $si_tv && defined $ri_maxviewers && defined $ri_privateviewers && defined $ri_numprivateviewers && defined $ri_numviewers) {
	# Why yes, it does.
	$si_tv_support=1;

	# add a 0 value if viewer values happen to be null
	if (!$ri_maxviewers) {$ri_maxviewers = '0'};
	if (!$ri_privateviewers) {$ri_privateviewers = '0'};
	if (!$ri_numviewers) {$ri_numviewers = '0'};
	if (!$ri_numprivateviewers) {$ri_numprivateviewers = '0'};
    }

    
    $os = &formatos("$si_version");
    if ($os eq "win"){
	$os = "<img src=\"$ImageURL\/osmask_windows.gif\" alt=\"Windows\">";
    } elsif ($os eq "linux") {
	$os = "<img src=\"$ImageURL\/osmask_linux.gif\" alt=\"Linux \/ UNIX\">";
    } else {
	$os = "&nbsp;";
    }

    if ($net_serverdedicated) {
	$net_serverdedicated = "Yes";
    } else {
	$net_serverdedicated = "No";
    };

    if ($si_spectators) {
	$si_spectators = "Allowed";
    } else {
	$si_spectators = "No";
    }
    
    if ($si_teamdamage) {
	$si_teamdamage = "Yes";
    } else {
	$si_teamdamage = "No";
    }

    if ($si_autobalance) {
	$si_autobalance = "Yes";
    } else {
	$si_autobalance = "No";
    }

    if ($si_shuffle) {
	$si_shuffle = "On";
    } else {
	$si_shuffle = "Off";
    }

    if ($si_allowvoting) {
	$si_allowvoting = "Allowed";
    } else {
	$si_allowvoting = "Disabled";
    }

    if ($si_isbuyingenabled) {
	$si_isbuyingenabled = "Yes";
    } else {
	$si_isbuyingenabled = "No"
    }

    if ($si_weaponstay) {
	$si_weaponstay = "Yes";
    } else {
	$si_weaponstay = "No";
    }
    
    $map = "\L$General[3]";
    $map =~ s/.map$//;
    $map =~ s/\.pk4$//;

    # Set map image to use based on query results
    $mapimg = &getmapimg("$map");

    # removed mp/ and ra4/ from map
    $map =~ s/^.*?\/(.*)/\1/i;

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

    if ($si_usepass eq "Yes") {
	print "<tr><td align=\"center\" style=\"padding:2px;\"><img src=\"$ImageURL/browser_icons/browser_locked.gif\" alt=\"Locked\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding:2px;\"><img src=\"$ImageURL/browser_icons/browser_locked_off.gif\" alt=\"Not Locked\"></td></tr>\n";
    }

    if ($net_serverdedicated eq "Yes") {
	print "<tr><td align=\"center\" style=\"padding:2px;\"><img src=\"$ImageURL/browser_icons/browser_dedicated.gif\" alt=\"Dedicated\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding:2px;\"><img src=\"$ImageURL/browser_icons/browser_dedicated_off.gif\" alt=\"Not Dedicated\"></td></tr>\n";
    };

    if ($sv_punkbuster eq "Enabled") {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/browser_icons/browser_pb.gif\" alt=\"Punkbuster On\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/browser_icons/browser_pb_off.gif\" alt=\"Punkbuster Off\"></td></tr>\n";
    }
    print "<tr><td style=\"padding:0px\">&nbsp;</td></tr>";
    if ($si_tv) {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/misc_icons/si_tv_on.gif\" alt=\"Q4 TV\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/misc_icons/si_tv_off.gif\" alt=\"Q4 TV\"></td></tr>\n";
    }
    if ($si_voicechat eq "Enabled") {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/misc_icons/voice_on.gif\" alt=\"Voice Chat On\"></td></tr>\n";
    } else {
	print "<tr><td align=\"center\" style=\"padding-top:2px;padding-bottom:5px\"><img src=\"$ImageURL/misc_icons/voice_off.gif\" alt=\"Voice Chat Off\"></td></tr>\n";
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
	print "<b>URL:</b> <a href=\"http://$url\" target=\"_blank\">$url</a></br>";
    }

    if ($administrator) {print "<b>Admin:</b> $administrator</br>";}
    # Get formatted version
    $si_version=&formatversion("$si_version");

    print qq!
	<br>
	<b>Protocol|Version:</b> $protocol|$si_version<br>
	<b>Dedicated Server:</b> $net_serverdedicated<br>
	<b>Pure Server:</b> $si_pure<br>
	<b>PunkBuster:</b> $sv_punkbuster<br>
	<b>Password Protected:</b> $si_usepass<br>
	!;
    # Calculate slot totals
    $si_maxplayers = $si_maxplayers - $si_privateplayers;
 
    if ($si_privateplayers) {
	print "<b>MaxPlayers:</b> $si_maxplayers <i>public</i> + $si_privateplayers <i>private</i><br>";
    } else {
	print "<b>MaxPlayers:</b> $si_maxplayers <i>public</i><br>";
    }

    if ($si_tv) {
	# Display Q4 TV info (if available)
	# Calculate TV slot totals
	$ri_pubviewers = $ri_maxviewers - $ri_privateviewers;
	
	if ($ri_privateviewers) {
	    print "<b>Q4TV Slots:</b> $ri_pubviewers <i>public</i> + $ri_privateviewers <i>private</i><br \/>";
	} else {
	    print "<b>Q4TV Slots:</b> $ri_pubviewers <i>public</i><br \/>";
	}
    }
    
    
    # If !gamename set value to 'none'
    if ($gamename =~ /^baseQUAKE4-1$/i || $gamename =~ /^Q4MP.*$/i) {
	$gamename = 'None';
    }
    
    print qq!
	<b>MinPlayers:</b> $si_minplayers<br>
	!;

    if ($si_fps) {
	print "<b>si_fps:</b> $si_fps<br>";
    }

    print qq!
	<br>
	<table width="100%" border="0" cellspacing="0" cellpadding="0">
	<tr>
        <td valign="top">
	<b>GameType:</b> $si_gametype<br>
	<b>Timelimit:</b> $si_timelimit<br>
	<b>Fraglimit:</b> $si_fraglimit<br>
	<b>Capturelimit:</b> $si_capturelimit<br>
	<b>TourneyLimit:</b> $si_tourneylimit<br><br>
	!;
	
	if ($gamename ne "None") {
	    my $server_mod_url=&getmodurl("$gamename");
	    if ($server_mod_url) {
		print "<a href=\"$server_mod_url\" target=\"_blank\"><font color=\"$browser_modcolor\">$gamename</font></a>";
	    } else {
		print "<font color=\"$browser_modcolor\">$gamename</font>";
	    }
	} else {
	    print "<b>Mod:</b> None";
	}

    print qq!
	</td><td valign="top">
	<b>Spectator:</b> $si_spectators<br>
	<b>Team Damage:</b> $si_teamdamage<br>
	<b>AutoBalance:</b> $si_autobalance<br>
	<b>Shuffle:</b> $si_shuffle<br>
	<b>Voting:</b> $si_allowvoting<br>
	<b>Weapons Stay:</b> $si_weaponstay<br>
	<b>Voice Chat:</b> $si_voicechat<br>
	<b>Allow Buying:</b> $si_isbuyingenabled
	!;
    
    if ($si_isbuyingenabled eq "Yes") {
	print qq!<br>
	    &nbsp;&nbsp&nbsp;&nbsp;start\: $si_buymodestartingcredits<br>
	    &nbsp;&nbsp&nbsp;&nbsp;min\: $si_buymodemincredits<br>
	    &nbsp;&nbsp;&nbsp;&nbsp;max\: $si_buymodemaxcredits
	    !;
    }
    
    print qq!
	</td>
	</tr>
	</table><br>!;

    if (-e "./q4mon-browser.pl" && $protocol) {
	if ($favfound) {
	    print qq!<div align="center"><span style="color:#000000;font-weight:bold;">*</span> <a href="javascript: removeFromCookieSpy('q4favs','$General[1]','$cookie_expire','$cookie_path','$cookie_domain')">Remove from Favorites</a> <span style="color:#000000;font-weight:bold;">*</span></div>!;
	} else {
	    print qq!<div align="center"><span style="color:#FFA931;font-weight:bold;">*</span> <a href="javascript: setCookieSpy('q4favs','$General[1]','$cookie_expire','$cookie_path','$cookie_domain')">Add To Favorites</a> <span style="color:#FFA931;font-weight:bold;">*</span></div>!;
	}
    }

    print qq!</td></tr></table></div>
	<br>
	<img src="$mapimg" width="230" height="158" alt="$map" class="mapimg"><br>
	CURRENT MAP<br><b>$map</b>
	<br></td>
	<td width="10" valign="top">&nbsp;</td>
	<td valign="top"><div align="left" style="padding-left:5px;">
	!;

#    @color_test_string=('^0^^00 ^1^^11 ^2^^22 ^3^^33 ^4^^44 ^5^^55 ^6^^66 ^7^^77 ^8^^88 ^9^^99','^iw00^iw01^iw02^iw03^iw04^iw05^iw06^iw07^iw08^iw09','^ivce^ivcd^ifdd^ifde^ifls^iflm^irgn^idbl^igrd^isct^ipbe^idse^ipse^ifve^idm0^idm1^iarr','^2X^+X^+X^+X^+X^+X^+X^+X^+X','^6^-X^-X^-X^-X^-X^-X^-X^+X^+X^+X^+X^+X^+X','^c998X^c887X^c776X^c665X^c554X^c443X^c332X^c443X^c554X^c665X^c776X^c887X^c998X^0');
#    foreach (@color_test_string) {
#	print "<div align=center style=font-weight:bold>",&getcolors("$_"),"</div>";
#    }
#    print "</br>";

    for ($i=0;$i < $si_maxplayers;$i++) {
	if ($i < $General[5]) {
	    print qq!<img src="$ImageURL\/misc_icons\/friend_off.gif" alt="slots">!;
	} else {
	    print qq!<img src="$ImageURL\/misc_icons\/friend_on.gif" alt="slots">!;
	}
    }

    print qq!</div>
	    <table border="0" cellspacing="0" cellpadding="0" class="playertable">
	    <tr align="center">
	    <td width="300" class="playertableheader" align="left"><b>NAME</b></td>
	    <td width="140" class="playertableheader" align="center"><b>CLAN</b></td>
	    <td width="35" class="playertableheader"><b>PING</b></td>
	    <td width="35" class="playertableheader"><b>SCORE</b></td>
	    </tr>
	    !;

    # Check to see if there's more than 0 players
    if ($General[5] == 0) {
	print qq!
	    <tr align="center"><td colspan="4" style="height:50px;">No Players</td></tr>
	    !;
    } else {
	# Add team color to playerline array

	# Reset Arrays incase multiple servers are queried
        @Team_Strogg = ();
	@Players_Strogg_Arr = ();
	@Score_Strogg_Arr = ();
        @Team_Marine = ();
	@Players_Marine_Arr = ();
	@Score_Marine_Arr = ();
        @Spectators = ();
	@Players_Arr = ();
	@Score_Arr = ();
	@Active_Players = ();
	@temp_player = ();

	# If team mod mode -  rewrite @PlayerLines elements with info given to us by supported team mods
	if ($show_mod_mode == 1 || $show_mod_mode == 2) {
	    # match scores from score_<team> to players_<team>

	    # Push player slot #s and scores in arrays
	    @Players_Strogg_Arr = split(/ /, $players_strogg);
	    @Players_Marine_Arr = split(/ /, $players_marine);
	    @Score_Strogg_Arr = split(/ /, $score_strogg);
	    @Score_Marine_Arr = split(/ /, $score_marine);

	    # Remove fist score because it is the overall team score
	    # and store it in $team_score_<team>
	    $team_score_strogg = shift(@Score_Strogg_Arr);
	    $team_score_marine = shift(@Score_Marine_Arr);

	    # Match slot number with corresponding score to a hash
	    our %Player_Scores = ();
	    our $arr_cnt=0;
	    foreach(@Players_Strogg_Arr) {
		$Player_Scores{$_} = $Score_Strogg_Arr[$arr_cnt];
		$arr_cnt++;
	    }
	    $arr_cnt=0;
	    foreach(@Players_Marine_Arr) {
		$Player_Scores{$_} = $Score_Marine_Arr[$arr_cnt];
		$arr_cnt++;
	    }
	    
	    @PlayerLines_New = ();
	    $rewrite_playerline_cnt=0;
	    foreach (@PlayerLines) {
		#name, ->score, ping, clan, slot, ->team;
		$temp_rewrite_element = "";		
		@_ = split(/,,/,$_);
		$rewrite_name="$_[0]";
		$rewrite_score=$Player_Scores{$_[4]};
		if (!$Player_Scores{$_[4]}) {
		    $rewrite_score = 0;
		}
		$rewrite_ping="$_[2]";
		$rewrite_clan="$_[3]";
		$rewrite_slot="$_[4]";
		
		# Lets find out what team they are on
		foreach (@Players_Strogg_Arr) {
		    if ($_[4] == $_) {
			$rewrite_team="strogg";
			goto TEAMFOUND;
		    }
		}
		foreach (@Players_Marine_Arr) {
		    if ($_[4] == $_) {
			$rewrite_team="marine";
			goto TEAMFOUND;
		    }
		}

		$rewrite_team="spec";
	      TEAMFOUND:
		$temp_rewrite_element = "$rewrite_name,,$rewrite_score,,$rewrite_ping,,$rewrite_clan,,$rewrite_slot,,$rewrite_team";
		
		# Write New info to temp array
		push(@PlayerLines_New, $temp_rewrite_element);

		$rewrite_playerline_cnt++;
	    }
	    
	    # Substitute old PlayerLines with updated one
	    @PlayerLines = @PlayerLines_New;
	    
	}

	# If mod mode 3 -  rewrite @PlayerLines elements with info given to us by supported team mods
	if ($show_mod_mode == 3) {
	    # match scores from scores to players_active
	    foreach (split(/ /, $players_active)) {
		push(@Players_Arr, $_);
	    }
	    foreach (split(/ /, $score)) {
		push(@Score_Arr, $_);
	    }
	    our %Player_Scores = ();
	    our $arr_cnt=0;
	    foreach(@Players_Arr) {
		$Player_Scores{$_} = $Score_Arr[$arr_cnt];
		$arr_cnt++;
	    }

	    @PlayerLines_New = ();
	    $rewrite_playerline_cnt=0;
	    foreach (@PlayerLines) {
		#name, ->score, ping, clan, slot, ->team;
		$temp_rewrite_element = "";		
		@_ = split(/,,/,$_);
		$rewrite_name="$_[0]";
		$rewrite_score=$Player_Scores{$_[4]};
		if (!$Player_Scores{$_[4]}) {
		    $rewrite_score = 0;
		}
		$rewrite_ping="$_[2]";
		$rewrite_clan="$_[3]";
		$rewrite_slot="$_[4]";
		
		# Lets find out if they are active or not
		foreach (@Players_Arr) {
		    if ($_[4] == $_) {
			$rewrite_team="active";
			goto TEAMFOUND;
		    }
		}
		$rewrite_team="spec";
	      TEAMFOUND:
		$temp_rewrite_element = "$rewrite_name,,$rewrite_score,,$rewrite_ping,,$rewrite_clan,,$rewrite_slot,,$rewrite_team";
		
		# Write New info to temp array
		push(@PlayerLines_New, $temp_rewrite_element);

		$rewrite_playerline_cnt++;
	    }
	    
	    # Substitute old PlayerLines with updated one
	    @PlayerLines = @PlayerLines_New;
	    
	}

	foreach (@PlayerLines) {
            if ($DEBUG) {
              debug:print "<font color=cccccc>$_</font><br>";
            }

            $temp_player="$_";
            if ($show_mod_mode == 1 || $show_mod_mode == 2 || $show_mod_mode ==3) {
                # Sort player to corresponding team
		@temp_player = split(/,,/,$temp_player);
		if ($temp_player[5] eq "strogg") {
		    push(@Team_Strogg, $temp_player);
		} elsif ($temp_player[5] eq "marine") {
		    push(@Team_Marine, $temp_player);
		} elsif ($temp_player[5] eq "active") {
		    push(@Active_Players, $temp_player);
                } else {
 		    push(@Spectators, $temp_player);
		}
                #Sort the marine players by frags
                foreach $I (0 .. $#Team_Marine) {
                    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $Team_Marine[$I]);
                    $Frags[$I] = $Frags[$I] . ".$I.marine";
                }
                @Name = ();
                @Address = ();
                @TheRest = ();
                @SortedFrags = sort {$b <=> $a} @Frags;
                @Frags = ();
                @SortedPlayerLinesMarine = ();
                foreach $I (0 .. $#SortedFrags) {
                    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
                    push (@SortedPlayerLinesMarine, $Team_Marine[$Index].",,$Team");
                }

                #Sort the strogg players by frags
                foreach $I (0 .. $#Team_Strogg) {
                    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $Team_Strogg[$I]);
                    $Frags[$I] = $Frags[$I] . ".$I.strogg";
                }
                @Name = ();
                @Address = ();
                @TheRest = ();
                @SortedFrags = sort {$b <=> $a} @Frags;
                @Frags = ();
                @SortedPlayerLinesStrogg = ();
                foreach $I (0 .. $#SortedFrags) {
                    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
                    push (@SortedPlayerLinesStrogg, $Team_Strogg[$Index].",,$Team");
                }

                #Sort the Active Players
                foreach $I (0 .. $#Active_Players) {
                    ($Name[$I], $Frags[$I], $TheRest[$I]) = split(/,,/, $Active_Players[$I]);
                    $Frags[$I] = $Frags[$I] . ".$I.active";
                }
                @Name = ();
                @Address = ();
                @TheRest = ();
                @SortedFrags = sort {$b <=> $a} @Frags;
                @Frags = ();
                @SortedPlayerLinesActive = ();
                foreach $I (0 .. $#SortedFrags) {
                    ($Frags, $Index, $Team) = split(/\./, $SortedFrags[$I]);
                    push (@SortedPlayerLinesActive, $Active_Players[$Index].",,$Team");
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
                if ($team_score_strogg > $team_score_marine) {
                    @SortedPlayerLines = (@SortedPlayerLinesStrogg,@SortedPlayerLinesMarine,@SortedPlayerLinesActive,@SortedPlayerLinesSpec);
                } else {
                    @SortedPlayerLines = (@SortedPlayerLinesMarine,@SortedPlayerLinesStrogg,@SortedPlayerLinesActive,@SortedPlayerLinesSpec);
                }

            } else {
		# ^ else no mod support with additional player/team info (vanilla q4)
                #Sort the players by frags (which actually doesn't work anyway).
		# Just incase it does someday tho ... :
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
	$spec_cnt=0;
	$strogg_cnt=0;
	$marine_cnt=0;
	foreach (@SortedPlayerLines) {
	    
	    @Player = split(/,,/,$_);

	    # Show name/clan titles in popup
	    if ($nametitles) {
		$nametitle=$Player[0];
		$clantitle=$Player[3];
	    }

	    # Give color to Playername and Clantag
	    $Player[0] = &getcolors("$Player[0]");
	    $Player[3] = &getcolors("$Player[3]");

	    # 
	    if ($Player[6] eq "active") {
		print qq!
		    <tr bgcolor="$background_row_active" onMouseover="this.style.backgroundColor=\'$highlight_row_active\'" onMouseout="this.style.backgroundColor=\'$background_row_active\'" style="font-size: 12px;">
		    <td align="center" style="border-right: 1px solid #484e27;" title="$nametitle"><b>&nbsp;$Player[0]</b></td>
		    <td align="center" style="border-right: 1px solid #484e27" title="$clantitle"><b>&nbsp;$Player[3]</b></td>
		    <td align="center">$Player[2]</td>
		    <td align="center">$Player[1]</td>
		    </tr>
		    !;
	    } elsif ($Player[6] eq "spec") {
		if (!$spec_cnt) {
		    print qq!	    
			<tr>
			<td colspan="4" height="20">&nbsp;</td>
			</tr>
			<tr><td colspan="4" align="left" style="font-size:13px;background-color:#4a4a4a;color:#ffffff;font-weight:bold;border-left:1px solid #a39c94;border-top:2px solid #696a65;border-bottom:1px solid #000000;background-image:url($ImageURL/misc_icons/icon_spec.gif);background-repeat: no-repeat;background-position: 2px 50%;" title="SPECTATORS"><span style="padding-left:21px">SPECTATORS</span></td></tr>!;
			$spec_cnt++;
		}
		print qq!	    
		    <tr bgcolor="$background_row_spec" onMouseover="this.style.backgroundColor=\'$highlight_row_spec\'" onMouseout="this.style.backgroundColor=\'$background_row_spec\'" style="font-size: 12px;">
		    <td align="center" style="border-right: 1px solid #424242;" title="$nametitle"><b>&nbsp;$Player[0]</b></td>
		    <td align="center" style="border-right: 1px solid #424242" title="$clantitle"><b>&nbsp;$Player[3]</b></td>
		    <td align="center">$Player[2]</td>
		    <td align="center">$Player[1]</td>
		    </tr>
		    !;
	    } elsif ($Player[6] eq "strogg") {
		if (!$strogg_cnt) {
		    print qq!
			<tr><td colspan="2" align="left" style="font-size:13px;background-color:#7b3b01;color:#ffffff;font-weight:bold;border-left:1px solid #c66814;border-top:2px solid #bd6017;border-bottom:1px solid #000000;background-image:url($ImageURL/misc_icons/icon_strogg.gif);background-repeat: no-repeat;background-position: 2px 50%;" title="STROGG"><span style="padding-left: 21px">STROGG</span></td>
			<td colspan="2" align="center" style="font-size:15px;background-color:#7b3b01;color:#ffffff;font-weight:bold;border-top:2px solid #bd6017;border-bottom:1px solid #000000" title="STROGG SCORE">$team_score_strogg</td>
</tr>!;
		    $strogg_cnt++;
		}
		print qq!
		    <tr bgcolor="$background_row_strogg" onMouseover="this.style.backgroundColor=\'$highlight_row_strogg\'" onMouseout="this.style.backgroundColor=\'$background_row_strogg\'" style="font-size: 12px;">
		    <td align="center" style="border-right: 1px solid #6f3404;" title="$nametitle"><b>&nbsp;$Player[0]</b></td>
		    <td align="center" style="border-right: 1px solid #6f3404" title="$clantitle"><b>&nbsp;$Player[3]</b></td>
		    <td align="center">$Player[2]</td>
		    <td align="center">$Player[1]</td>
		    </tr>
		    !;
	    } elsif ($Player[6] eq "marine") {
		if (!$marine_cnt) {
		    print qq!
			<tr><td colspan="2" align="left" style="font-size:13px;background-color:#334f14;color:#ffffff;font-weight:bold;border-left:1px solid #5d8230;border-top:2px solid #597f2f;border-bottom:1px solid #000000;background-image:url($ImageURL/misc_icons/icon_marine.gif);background-repeat: no-repeat;background-position: 2px 50%;" title="MARINE"><span style="padding-left: 21px">MARINE</span></td>
			<td colspan="2" align="center" style="font-size:15px;background-color:#334f14;color:#ffffff;font-weight:bold;border-top:2px solid #597f2f;border-bottom:1px solid #000000" title="MARINE SCORE">$team_score_marine</td>
			</tr>!;
		    $marine_cnt++;
		}
		print qq!
		    <tr bgcolor="$background_row_marine" onMouseover="this.style.backgroundColor=\'$highlight_row_marine\'" onMouseout="this.style.backgroundColor=\'$background_row_marine\'" style="font-size: 12px;">
		    <td align="center" style="border-right: 1px solid #2c4811;" title="$nametitle"><b>&nbsp;$Player[0]</b></td>
		    <td align="center" style="border-right: 1px solid #2c4811" title="$clantitle"><b>&nbsp;$Player[3]</b></td>
		    <td align="center">$Player[2]</td>
		    <td align="center">$Player[1]</td>
		    </tr>
		    !;
	    } else {
		print qq!	    
                    <tr bgcolor="" onMouseover="this.style.backgroundColor=\'$highlight_row\'" onMouseout="this.style.backgroundColor=\'\'" style="font-size: 12px;">
		    <td align="center" style="border-right: 1px solid #484e27;" title="$nametitle"><b>&nbsp;$Player[0]</b></td>
		    <td align="center" style="border-right: 1px solid #484e27" title="$clantitle"><b>&nbsp;$Player[3]</b></td>
		    <td align="center">$Player[2]</td>
		    <td align="center">$Player[1]</td>
		    </tr>
		    !;
	    }
	    
	    # Add each players ping for avg calculation later
	    $PingTotal = $PingTotal + $Player[2];
	}
	# Calculate average ping
	$PingAvg = int ($PingTotal / $General[5]);
    }
    
    print qq!
	</table>
	!;
    
    print qq!
	<table border="0" cellpadding="0" cellspacing="0" width="100%"><tr><td align="left">!;

    # Display player slot availablility
    if ($General[5] >= $si_maxplayers) {
	print qq!<span class="totalplayers"><span style="color:$server_full_color;font-weight:bold;"><img src="$ImageURL/misc_icons/friend_off.gif" alt="Players"> $General[5]/$si_maxplayers</span></span>!;
    } else {
	print qq!<span class="totalplayers"><img src="$ImageURL/misc_icons/friend_off.gif" alt="Players"> $General[5]/$si_maxplayers</span>!;
    }

    # Display q4tv slot availablility (if available and enabled)
    if ($si_tv_support && $si_tv) {
	# Lets display both private and pub slots seperately
	print qq!<br /><img src="$ImageURL/misc_icons/si_tv_on.gif" alt="Q4 TV - Pub\/lic (Pri\/vate)" border="0">!;
	
	# PUBLIC:
	if (($ri_numviewers - $ri_numprivateviewers) >= ($ri_maxviewers - $ri_privateviewers)) {
	    # Public slots are full
	    print qq!<span class="totalplayers"><span style="color:$server_full_color;font-weight:bold;"> !;
	    print ($ri_numviewers - $ri_numprivateviewers);
	    print "\/",($ri_maxviewers - $ri_privateviewers),"<\/span><\/span>";
	} else {
	    # Public slots available
	    print qq!<span class="totalplayers"> !;
	    print ($ri_numviewers - $ri_numprivateviewers);
	    print "\/",($ri_maxviewers - $ri_privateviewers),"<\/span>";
	}
	
	# PRIVATE:
	# Only display if we have available private slots
	if ($ri_privateviewers) {
	    if ($ri_numprivateviewers >= $ri_privateviewers) {
		# Private slots are full
		print qq! <span class="totalplayers"><span style="color:$server_full_color;font-weight:bold;"><i>\($ri_numprivateviewers/$ri_privateviewers\)</i><\/span><\/span>!;
	    } else {
		# Public slots available
		print qq! <span class="totalplayers"><i>\($ri_numprivateviewers/$ri_privateviewers\)</i><\/span>!;
	    }
	}
    }
    print qq!
	<br />!;

    if ($General[5] > "0") {
        if ($PingAvg == "0") {
            print qq!
                Average ping: <span class="pingeq0">$PingAvg</span>
                !;
        } elsif ($PingAvg < "100") {
            print qq!
                Avg Ping: <span class="pinglt100">$PingAvg</span>
                !;
        } elsif ($PingAvg > "200") {
            print qq!
                Average ping: <span class="pinggt200">$PingAvg</span>
                !;
        } else {
            print qq!
                Average ping: <span class="ping100to200">$PingAvg</span>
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
	if (!$score_time) {
	    $score_time = "Unknown";
	}
        if ($score_time =~ /^\d.*:.*\d$/) {
            print qq!
                <span style="font-size:10px;font-weight:bold">Time Remaining: $score_time</span>
                !;
        } else {
            print qq!
                <span style="font-size:10px;font-weight:bold">Status: $score_time</span>
                !;
        }
        print "</td></tr></table></td>\n";
    }
    if (($show_mod_mode == 1 || $show_mod_mode == 2)) {
        print qq!
            <td align="right" valign="top"><table border="0" cellspacing="0" cellpadding="0">
            <tr>!;

        if (($show_mod_mode == 1) && $si_fraglimit ne "None") {
            print qq!
                <td class="scoremax">$si_fraglimit</td>
                <td style="width:2px">&nbsp;</td>!;
        } elsif ($show_mod_mode == 2 && $si_capturelimit ne "None") {
            print qq!
                <td class="scoremax">$si_capturelimit</td>
                <td style="width:2px">&nbsp;</td>!;
        }

	if (!$team_score_strogg) {
	    $team_score_strogg = "0";
	}
	if (!$team_score_marine) {
            $team_score_marine = "0";
        }

        print qq!
            <td class="scorestrogg">$team_score_strogg</td>
            <td style="width:2px">&nbsp;</td>
            <td class="scoremarine">$team_score_marine</td>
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
		  <form name="$Trafurl" action="">
                  <select name="q_launcher" class="formobj" id="q_launcher_$Trafurl">
                    <option value="select" selected>Select a launcher</option>
                    <option value="divider">-------------------------------</option>
                    <option value="Qtracker">Qtracker - www.qtracker.com</option>
                    <option value="HLSW">HLSW - www.hlsw.net</option>
                    <option value="KQUERY">KQUERY - www.kquery.com</option>
		    <option value="XFIRE">XFIRE - www.xfire.com</option>
		    </select><br>!;

    if ($instantconnect) {
	print qq!<label>Instant Connect <input type="checkbox" name="instantconnect" id="instantconnect_$Trafurl" checked onClick="javascript: setCookie('q4instantconnect','$cookie_expire','$cookie_path','$cookie_domain')"></label>!;
    } else {
	print qq!<label>Instant Connect <input type="checkbox" name="instantconnect" id="instantconnect_$Trafurl" onClick="javascript: setCookie('q4instantconnect','$cookie_expire','$cookie_path','$cookie_domain')"></label>!;
    }

    print qq!</form></td>
              </tr>
              </table>
	      </div>!;
	  }

    print qq! <div align="center"><a href="javascript: window.location.reload();">.refresh page.</a></div>
	      </td></tr></table>
	    <br>
	    <table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-bottom: 1px solid #484e27; border-right: 0px; border-left: 0px;"> 
	    <tr> 
            <td height="13" align="left"></td> 
	    </tr> 
	    </table>
	    !;
    $server_count++;

    # Undefine vars
    ($score_strogg,$score_marine,$players_strogg,$players_marine,$score_time,$score,$players_active,$si_tv,$ri_maxviewers,$ri_privateviewers,$ri_numprivateviewers,$ri_numviewers) = undef;

} # End of the server stats loop...
LOOPEND:

print qq!
    <br>
    <br>
    <div align="center" style="width:80%;border-bottom:1px solid $browser_mo_highlight;"><b>Q4mon v$version</b></div>
    <div align="right">slackX : <a href="http://www.dev1ance.net/" target="_blank">http://www.dev1ance.net/</a><br>Source: <a href="https://github.com/Poil/qxmon" target="_blank">github.com/Poil/qxmon</a></div>
</td></tr></table>
    <br />
    <br /> 
    </center>
    </BODY>
    </HTML>

!;

exit;
# End of the main program

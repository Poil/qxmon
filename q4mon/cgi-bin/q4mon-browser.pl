#!/usr/bin/perl
require "./q4mon_includes/q4mon-functions.pl";
require "./config.pl";

use CGI;
if ($use_hires) {
    require "./q4mon_includes/hires.pl";
}
if ($use_geoip) {
    require "./q4mon_includes/geoip.pl";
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
#######################################################################
# Get current time for page generation stats
if ($use_hires) {
    $stime = Time::HiRes::time();
} else {
    $stime = time();
}
#######################################################################
my $cgi=new CGI;

# Retreive passed variables
our $q_protocol = h(scalar $cgi->param('q_protocol'));
our $q_gametype = h(scalar $cgi->param('q_gametype'));
our $q_map = h(scalar $cgi->param('q_map'));
our $q_sort = h(scalar $cgi->param('q_sort'));
our $q_master = h(scalar $cgi->param('q_master'));
our $q_showempty = h(scalar $cgi->param('q_showempty'));
our $q_showfull = h(scalar $cgi->param('q_showfull'));
our $q_showlocked = h(scalar $cgi->param('q_showlocked'));
our $q_showtv = h(scalar $cgi->param('q_showtv'));
our $q_pureonly = h(scalar $cgi->param('q_pureonly'));
our $q_pbonly = h(scalar $cgi->param('q_pbonly'));
our $q_favsonly = h(scalar $cgi->param('q_favsonly'));
our $q_mod = h(scalar $cgi->param('q_mod'));
our $q_country = h(scalar $cgi->param('q_country'));
our $q_search_type = h(scalar $cgi->param('q_search_type'));
our $q_search_string = h(scalar $cgi->param('q_search_string'));
our $browser_func = h(scalar $cgi->param('browser_func'));
our $q_master_search = h(scalar $cgi->param('q_master_search'));

# format wildcards for regexp
if ($q_map) {
    our $q_map_search = quotemeta("$q_map");
    $q_map_search =~ s/\\\*/\.\*/g;
}
if ($q_mod) {
    our $q_mod_search = quotemeta("$q_mod");
    $q_mod_search =~ s/\\\*/\.\*/g;
}
if ($q_country) {
    our $q_country_search = quotemeta("$q_country");
    $q_country_search =~ s/\\\*/\.\*/g;
}
if (our $q_search_string_search = $q_search_string) {
    # Remove leading and trailing spaces
    $q_search_string_search =~ s/^\s*(\S.*\S).*$/\1/;
    # Add slashes
    $q_search_string_search = quotemeta("$q_search_string_search");
    # Substitute \* to .* for regexp wildcard
    $q_search_string_search =~ s/\\\*/\.\*/g;
    $q_search_string_search =~ s/&/&amp;/g;
    $q_search_string_search =~ s/</&lt;/g;
    $q_search_string_search =~ s/>/&gt;/g;
}

# Set default checkbox
if (!$browser_func || $browser_func eq "CLEAR RESULTS") {
    $q_showfull = "1";
    $q_showempty = "1";
    $q_showlocked = "1";
    $q_sort = "Ping";
}

print $cgi->header();
#$! = 1;
#print "Content-type: text/html\n";


#<\!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
print qq!
<\!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
<HTML>
<HEAD>
<TITLE>QX| Q4MON - Quake 4 Server Browser and Monitor</TITLE>

<link href="$stylesheet" rel="stylesheet" type="text/css" />
<meta name="description" content="Quake 4 Server Browser and Game Monitor" />
<meta name="Keywords" CONTENT="q4mon, q4, quake 4, server monitor, game browser" />
<meta name="robots" content="ALL" />
<meta name="rating" content="General" />
<meta name="revisit-after" content="1 day" />
<meta name="classification" content="Entertainment" />
<script src="http://www.google-analytics.com/urchin.js" type="text/javascript"></script>
<script type="text/javascript">
	_uacct = "UA-72337-2";
	urchinTracker();
</script>
<script type="text/javascript">
<\!--
function setselectcheck(theRowObj,theRow,action,serveraddress,servername) {
    if (action == 'click') {
	// Get the value of the radio button we just clicked: true or false;
	thischeckedvalue=document.getElementById('server_row_check' + theRow).checked;
	
	if (thischeckedvalue == false) {
	    // check the option is not checked
	    document.getElementById('server_row_check' + theRow).checked=true;

	    // Is there already another row highlighted?;
	    if (document.resultsform.rowselected.value == 'none') {
		// NO;
		// set this tr with background color;
		theRowObj.style.backgroundColor='$browser_onclick_selected';
	    } else {
		// YES;
		// Get the value of the currently selected row from hidden field;
		highlightselectedrow=document.resultsform.rowselected.value;

		// Remove background color from other selected row;
		document.getElementById('server_row_highlight' + highlightselectedrow).style.backgroundColor='';

		// set this tr with background color;
		theRowObj.style.backgroundColor='$browser_onclick_selected';
	    }

	    // Set hidden value to server ip;
	    document.resultsform.selectedserverip.value=serveraddress;
	    // Set selected row number to hidden field;
	    document.resultsform.rowselected.value=(theRow);

	    // Set the layer text to display currently selected server;
	    MM_setTextOfLayer('serverselectlayer','',servername);

	    // Call the write favorites funct to display the proper fav button;
	    writeFavButton('selected','$ImageURL','$cookie_expire','$cookie_path','$cookie_domain');
	} else {
	    // uncheck radio button
	    document.getElementById('server_row_check' + theRow).checked=false;
	    
	    // remove the highlight background color
	    theRowObj.style.backgroundColor='';
	    
	    // Set hidden value to server ip;
	    document.resultsform.selectedserverip.value='0'; 

	    // Set selected row number of hidden field to none;
	    document.resultsform.rowselected.value='none';

	    // resets layer text to display no selected server;
	    MM_setTextOfLayer('serverselectlayer','','No Server Selected');

	    // Call the write favorites funct to display the proper fav button;
	    writeFavButton('deselected','$ImageURL','$cookie_expire','$cookie_path','$cookie_domain');
	}
    } else if (action == 'over') {
	// Get the value of the currently selected row from hidden field;
	highlightselectedrow=document.resultsform.rowselected.value;

	// ignore highlighting if the row is already selected/highlighted;
	if (theRow \!= highlightselectedrow) {
	    theRowObj.style.backgroundColor='$browser_mo_highlight'; 
	}
    } else if (action == 'out') {
	// Get the value of the currently selected row from hidden field;
	highlightselectedrow=document.resultsform.rowselected.value;

	// ignore unhighlighting if the row is already selected/highlighted;
	if (theRow \!= highlightselectedrow) {
	    theRowObj.style.backgroundColor=''; 
	}    
    }
}
//-->
</SCRIPT>
<script type="text/javascript" src="/q4mon/js_functions.js"></script>

</HEAD>
<BODY onLoad=\"MM_preloadImages('$ImageURL/buttons/get_new_list_mover.gif','$ImageURL/buttons/clear_sorting_mover.gif','$ImageURL/buttons/join_server_mover.gif','$ImageURL/buttons/add_to_fav_mover.gif','$ImageURL/buttons/remove_fav_mover.gif','$ImageURL/buttons/remove_fav.gif','$ImageURL/buttons/find_player_mover.gif','$ImageURL/buttons/search_button_mover.gif')!;

if($browser_func eq "SHOWFINDPLAYERCLAN") {
    print ';document.query3.textbox.focus()';
}

print qq!\">
<DIV ID="d11" CLASS="d11"></DIV>
<form name="cookienfo" action=""><input type="hidden" name="favorites" value="$favorites[0]" /></form>
<center>
      <table border="0" cellpadding="0" cellspacing="0" class="mainbrowsertable">
      <tr>
        <td align="center"><form method="get" action="q4mon-browser.pl" name="query1" onsubmit="return validategetnewlist();">
         <table border="0" cellspacing="0" cellpadding="0" class="headertable">
            <tr>
              <td colspan="3" id="mid"><table cellpadding="0" cellspacing="0" style="width:100%">
                  <tr>
                    <td style="color:#cccccc;font-weight:bold;"><table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr style="padding-bottom:5px">
                          <td>Game Type:</td>
                             <td><select name="q_gametype" id="q_gametype" class="formobj" tabindex="1">!;
# Write Gametype Listbox
my @temp_list=('ALL','------------------','Arena CTF','CTF','DeadZone','DM','Team DM','Tourney','------------------','Clan Arena','CTFS','Duel','Freezetag','MatchMode','RA4');
foreach (@temp_list) {
    my $selected = "";
    if ($_ eq "$q_gametype") {
	$selected = "selected";
    }
    print "<option value=\"$_\" $selected>$_</option>";
    $selected="";
}
print qq!</select></td></tr><tr><td>Map:</td><td>!;
# Get Filter Map text if submitted
if ($q_map) {
    print "<input name=\"q_map\" type=\"text\" class=\"formobj\" tabindex=\"2\" value=\"$q_map\" \/>";
} else {
    print "<input name=\"q_map\" type=\"text\" class=\"formobj\" tabindex=\"2\" \/>";
}
print qq!</td></tr><tr><td>Mod:</td><td>!;
# Get Filter Mod text if submitted
if ($q_mod) {
    print "<input name=\"q_mod\" type=\"text\" class=\"formobj\" tabindex=\"3\" value=\"$q_mod\" \/>";
} else {
    print "<input name=\"q_mod\" type=\"text\" class=\"formobj\" tabindex=\"3\" \/>";
}

if ($use_geoip) {
    print qq!</td></tr><tr><td>Country:</td><td>!;
# Get Country filter text if submitted
    if ($q_country) {
	print "<input name=\"q_country\" type=\"text\" class=\"formobj\" tabindex=\"4\" value=\"$q_country\" \/>";
    } else {
	print "<input name=\"q_country\" type=\"text\" class=\"formobj\" tabindex=\"4\" \/>";
    }
}
print qq!</td></tr></table>
                  </td>
                    <td align="center"><a href="./"><img src="$ImageURL/logo/qxmon.gif" alt="qxmon" border="0" /></a></td>
                    <td><table width="100%" border="0" cellspacing="0" cellpadding="0">
                        <tr style="padding-bottom:5px">
                          <td>Sort by:</td>
                             <td><select name="q_sort" class="formobj" tabindex="5">!;
# Write 'Sort by' Listbox
if ($use_geoip) {
    @temp_list=('Number of Players','Country','Ping','Game Type','Map','Mod','Default List Order');
} else {
    @temp_list=('Number of Players','Ping','Game Type','Map','Mod','Default List Order');
}
foreach (@temp_list) {
    my $selected = "";
    if ($_ eq "$q_sort") {
	$selected = "selected";
    }
    print "<option value=\"$_\" $selected>$_</option>";
    $selected="";
}
print qq!</select></td></tr><tr><td>\n!;
# Get values for show empty
if ($q_showempty) {
    print "<input name=\"q_showempty\" type=\"checkbox\" tabindex=\"6\" value=\"1\" checked \/>";
} else {
    print "<input name=\"q_showempty\" type=\"checkbox\" tabindex=\"6\" value=\"1\" \/>";
}
print qq! <img src="$ImageURL/misc_icons/friend_on.gif" alt="empty" /> Show Empty</td><td>\n!;
# Get values for pure only
if ($q_pureonly) {
    print "<input name=\"q_pureonly\" type=\"checkbox\" tabindex=\"9\" value=\"1\" checked \/>";
} else {
    print "<input name=\"q_pureonly\" type=\"checkbox\" tabindex=\"9\" value=\"1\" \/>";
}
print qq! Pure Servers Only</td></tr><tr><td>\n!;
# Get values for show full
if ($q_showfull) {
    print "<input name=\"q_showfull\" type=\"checkbox\" tabindex=\"7\" value=\"1\" checked \/>";
} else {
    print "<input name=\"q_showfull\" type=\"checkbox\" tabindex=\"7\" value=\"1\" \/>";
}
print qq! <img src="$ImageURL/misc_icons/friend_off.gif" alt="full" /> Show Full</td><td>\n!;
# Get values for pb only
if ($q_pbonly) {
    print "<input name=\"q_pbonly\" type=\"checkbox\" tabindex=\"10\" value=\"1\" checked \/>";
} else {
    print "<input name=\"q_pbonly\" type=\"checkbox\" tabindex=\"10\" value=\"1\" \/>";
}
print qq! <img src="$ImageURL/browser_icons/browser_pb.gif" alt="PunkBuster" /> PB Servers Only</td></tr><tr><td>\n!;
# get values for show locked
if ($q_showlocked) {
    print "<input name=\"q_showlocked\" type=\"checkbox\" value=\"1\" tabindex=\"8\" checked \/>";
} else {
    print "<input name=\"q_showlocked\" type=\"checkbox\" value=\"1\" tabindex=\"8\" \/>";
}

print qq! <img src="$ImageURL/browser_icons/browser_locked.gif" alt="Locked" /> Show Locked</td><td>\n!;
# Get values for favs only
if ($q_favsonly){
    print "<input name=\"q_favsonly\" type=\"checkbox\" tabindex=\"11\" value=\"1\" checked \/>";
} else {
    print "<input name=\"q_favsonly\" type=\"checkbox\" tabindex=\"11\" value=\"1\" \/>";
}
print qq! <img src="$ImageURL/misc_icons/favs.gif" alt="fav" /> Favorites Only ($fav_count)</td></tr><tr><td>\n!;
# get values for show TV
if ($q_showtv) {
   print "<input name=\"q_showtv\" type=\"checkbox\" value=\"1\" tabindex=\"11\" checked \/>";
} else {
   print "<input name=\"q_showtv\" type=\"checkbox\" value=\"1\" tabindex=\"11\" \/>";
}
print qq! <img src="$ImageURL/browser_icons/si_tv_on.gif" alt="Q4TV" /> Show TV</td><td>\n!;

print qq! </td><td></td></tr>
             </table></td>
                  </tr>
                </table></td>
            </tr>
            <tr>
              <td id="ll"><div align="left" style="margin-left:5px;"><i>wildc*rds are allow*d</i></div></td>
              <td align="center" id="lc"><label>Query
              <select name="q_master" class="formobj" tabindex="12">\n!;
# Write Master Listbox
if ($browser_cache && -e $browser_cache) {
    @temp_list=('Local Cache','q4master.idsoftware.com');
} else {
    @temp_list=('q4master.idsoftware.com');
}

foreach (@temp_list) {
    my $selected = "";
    if ($_ eq "$q_master") {
	$selected = "selected";
    }

    if ($_ eq "Local Cache") {
	print "<option value=\"$_\" $selected>$_ (Recommended)</option>";
    } else {
	print "<option value=\"$_\" $selected>$_</option>";
    }
    $selected="";
}
print qq!</select>
                </label><br />
                <label>Protocol / Point Release
                <select name="q_protocol" class="formobj" tabindex="13" style="margin-top:5px">\n!;
# Write Protocol Listbox
my @temp_list=('2.85','2.86','2.77','2.76','2.71','2.69','2.68','2.67','2.62','2.63','Q4 Demo');
foreach (@temp_list) {
    my $selected = "";
    if ($_ eq "$q_protocol") {
	$selected = "selected";
    }
    print "<option value=\"$_\" $selected>";
    if ($_ eq 2.85) {
        print "2.85 - (v 1.4.2)";
    } elsif ($_ eq 2.86) {
        print "2.86 - (v 1.4.2 Demo)";
    } elsif ($_ eq 2.77) {
        print "2.77 - (v 1.4.1)";
    } elsif ($_ eq 2.76) {
	print "2.76 - (v 1.4)";
    } elsif ($_ eq 2.71) {
	print "2.71 - (v 1.3)";
    } elsif ($_ eq 2.69) {
	print "2.69 - (v 1.2)";
    } elsif ($_ eq 2.68) {
	print "2.68 - (v 1.1 Final)";
    } elsif ($_ eq 2.67) {
	print "2.67 - (v 1.1 Beta)";
    } elsif ($_ eq 2.62) {
	print "2.62 - (v 1.0.x)";
    } elsif ($_ eq 2.63) {
	print "2.63 - (v 1.0 German?)";
    } elsif ($_ eq "Q4 Demo") {
	print "2.64\/66 - (Demo)";
    }

    print "</option>";
    $selected="";
}
print qq!</select>
                </label></td>
              <td align="center" id="lr"><input type="image" value="GET NEW LIST" src="$ImageURL/buttons/get_new_list.gif" id="getnewlist" onMouseOver="MM_swapImage('getnewlist','','$ImageURL/buttons/get_new_list_mover.gif',1)" onMouseOut="MM_swapImgRestore()" />
                <input name="browser_func" type="hidden" value="GET NEW LIST" />
              </td>
            </tr>
          </table>
        </form>
        <table border="0" cellpadding="0" cellspacing="0" style="padding-top:20px">
          <tr>
            <td>
    !;

######### END OF SEARCH HEADER
$total_scanned_servers="0";
$total_scanned_players="0";

if ($browser_func eq "GET NEW LIST" || $browser_func eq "SEARCH") {
    # Set a temp 'key' for matching playername with the server
    our $temp_server_address;
    # Create a query_results list based on search type
    &parseQueryResults("$browser_func");

    # Attempt to get total servers scanned
    @q4m_line = split(/,,/,$query_results[0]);
    if ($q4m_line[0] eq 'Q4M') { 
	$total_scanned_servers=$q4m_line[2];
	shift @query_results;
    } else {
	$total_scanned_servers='Unknown';
    }

    # Load values for each server into separate element of array
    our @server_array = ();
    our $temp_element_value;
    our $displayed_servers_cnt;
    our $displayed_players_cnt;
    our $row_number = 0;

    foreach (@query_results) {
	if ($_) {
	    if ((@_ = split(/,,/,$_)) && $_[0] eq "Q4S") {
		# Server Info
		$temp_server_address=$_[1];
		$server_address=$_[1];
		$server_hostname=$_[2];
		$server_map=$_[3];
		$server_maxplayers=$_[4];
		$server_currentplayers=$_[5];

		if ($browser_func ne "SEARCH") {
		    # Add number of currentplayers to total scanned
		    # Search scans calculate this in another function because they filter servers early
		    $total_scanned_players=$total_scanned_players + $server_currentplayers;
		}

		$server_ping=$_[6];
		
		# Add sort key if is one of the above
		# Put info into a temp value
		if ($q_sort eq "Number of Players") {
		    $temp_element_value="$server_currentplayers,,$server_address,,$server_hostname,,$server_map,,$server_maxplayers,,$server_currentplayers,,$server_ping,,";
		} elsif ($q_sort eq "Ping") {
		    $temp_element_value="$server_ping,,$server_address,,$server_hostname,,$server_map,,$server_maxplayers,,$server_currentplayers,,$server_ping,,";
		} elsif ($q_sort eq "Map") {
		    $temp_element_value="$server_map,,$server_address,,$server_hostname,,$server_map,,$server_maxplayers,,$server_currentplayers,,$server_ping,,";
		} else {
		    $temp_element_value="$server_address,,$server_hostname,,$server_map,,$server_maxplayers,,$server_currentplayers,,$server_ping,,";
		}
	    } elsif ((@_ = split(/,,/,$_)) && $_[0] =~ /^protocol=.*$/) {
		# Server Rules
		
		# Reset some values which weren't preset in all point releases
		# Reset si_fps
		$si_fps = 0;
		# Reset si_tv
		$si_tv = 0;
		$ri_maxviewers = 0;
		$ri_numviewers = 0;

		for (split ',,', $_) {
		    if (($var_name, $var_value) = split /=/) {
			$var_name =~ tr/A-Z/a-z/;
			next unless qx_rule_ok($var_name);
			${$var_name} = $var_value;
		    }
		}
		$server_usepass = $si_usepass;
		$server_dedicated = $net_serverdedicated;
		$server_gametype = $si_gametype;
		$server_punkbuster = $sv_punkbuster;
		$server_pure = $si_pure;
		$server_os = &formatos("$si_version");
		$server_tv = $si_tv;
		$server_ri_maxviewers = $ri_maxviewers;
		$server_ri_numviewers = $ri_numviewers;

		# This is a bit messy but does work
		# If this is a Q4TV enabled server, we need to subtract server_currentplayers
		# from total_scanned_players (which was just added) and calculate
		# totals based on $server_ri_maxviewers and $server_ri_numviewers
		if ($server_tv) {
		    if ($browser_func ne "SEARCH") {
			# Add number of currentplayers to total scanned
			# Search scans calculate this in another function because they filter servers early
			$total_scanned_players=$total_scanned_players - $server_currentplayers;
			$total_scanned_players=$total_scanned_players + $server_ri_numviewers;
		    }
		}

		# Find Server Country name if geoip is enabled
		if ($use_geoip) {
		    # Get the country name
		    @gin = split(/:/, $server_address);
		    $server_country = $gi->country_name_by_addr("$gin[0]");
		} else {
		    $server_country = '&nbsp;';
		}
		
		# Make sure we have a key to sort if no mod.
		#if (!$fs_game || $fs_game =~ /^q4base$/i) {
		#    $server_mod = "zzzzzz";
		#} else {
		#    $server_mod = $fs_game;
		#}
		if ($gamename =~ /^Q4MP.*$/i) {
		    $gamename = 'baseQUAKE4-1';
		}
		$server_mod = $gamename;
		$server_mod =~ s/baseQUAKE4-1/zzzzzz/g;

		if ($q_sort eq "Mod") {
		    # append info to $temp_element_value
		    $temp_element_value = "$server_mod,,".$temp_element_value."$server_usepass,,$server_dedicated,,$server_gametype,,$server_punkbuster,,$si_pure,,$gamename,,$si_timelimit,,$si_fraglimit,,$si_teamdamage,,$si_fps,,$si_pure,,$si_spectators,,$server_os,,$server_country,,$protocol,,$server_tv,,$server_ri_maxviewers,,$server_ri_numviewers";
		} elsif ($q_sort eq "Default List Order") {
		    $temp_element_value = "0,,".$temp_element_value."$server_usepass,,$server_dedicated,,$server_gametype,,$server_punkbuster,,$si_pure,,$gamename,,$si_timelimit,,$si_fraglimit,,$si_teamdamage,,$si_fps,,$si_pure,,$si_spectators,,$server_os,,$server_country,,$protocol,,$server_tv,,$server_ri_maxviewers,,$server_ri_numviewers";
		} elsif ($q_sort eq "Game Type") {
		    $temp_element_value = "$server_gametype,,".$temp_element_value."$server_usepass,,$server_dedicated,,$server_gametype,,$server_punkbuster,,$si_pure,,$gamename,,$si_timelimit,,$si_fraglimit,,$si_teamdamage,,$si_fps,,$si_pure,,$si_spectators,,$server_os,,$server_country,,$protocol,,$server_tv,,$server_ri_maxviewers,,$server_ri_numviewers";
		} elsif ($q_sort eq "Country") {
		    $temp_element_value = "$server_country,,".$temp_element_value."$server_usepass,,$server_dedicated,,$server_gametype,,$server_punkbuster,,$si_pure,,$gamename,,$si_timelimit,,$si_fraglimit,,$si_teamdamage,,$si_fps,,$si_pure,,$si_spectators,,$server_os,,$server_country,,$protocol,,$server_tv,,$server_ri_maxviewers,,$server_ri_numviewers";
		} else {
		    $temp_element_value = $temp_element_value."$server_usepass,,$server_dedicated,,$server_gametype,,$server_punkbuster,,$si_pure,,$gamename,,$si_timelimit,,$si_fraglimit,,$si_teamdamage,,$si_fps,,$si_pure,,$si_spectators,,$server_os,,$server_country,,$protocol,,$server_tv,,$server_ri_maxviewers,,$server_ri_numviewers";
		}
		
		# If we're searching for a player/clan.  Add something for the first sort element.
		if ($browser_func eq "SEARCH") {
		    $temp_element_value = "search,,".$temp_element_value;
		}
		# Send server info to filtering sub
		&FilterBrowserResults("$temp_element_value");

		# clear out mod value for next pass
		$server_mod = "";
		next;
	    } else {
		# Server Player info
		$player_hash_value=$player_hash_value."$_~,~";
		next;
	    }
	} else {
	    if ($player_hash_value) {
		$players_hash{$temp_server_address} = "$player_hash_value";
	    }
	    $player_hash_value="";
	}
    }

    # Sort @server_array by $q_sort
    if ($q_sort eq "Number of Players") {
	@server_array_sorted = reverse sort { $a <=> $b } @server_array;
    } elsif ($q_sort eq "Ping") {
	@server_array_sorted = sort { $a <=> $b } @server_array;
    } elsif ($q_sort eq "Mod") {
	@server_array_sorted = sort { lc $a cmp lc $b } @server_array;
    } elsif ($q_sort eq "Map") {
	@server_array_sorted = sort { lc $a cmp lc $b } @server_array;
    } elsif ($q_sort eq "Game Type") {
	@server_array_sorted = sort { lc $a cmp lc $b } @server_array;
    } elsif ($q_sort eq "Country") {
	@server_array_sorted = sort { lc $a cmp lc $b } @server_array;
    } else {
	@server_array_sorted = @server_array;
    }
    @server_array = ();
}

# If no results set to 0
if (!$displayed_servers_cnt) {$displayed_servers_cnt=0};
if (!$displayed_players_cnt) {$displayed_players_cnt=0};

print qq!
    <table border="0" cellspacing="0" cellpadding="0" class="querybar">
    <tr>
    <td style="width:17px;background-image: url($ImageURL/browser_icons/browser_resultsbar_left.gif)">&nbsp;</td>
    <td style="background-image: url($ImageURL/browser_icons/browser_resultsbar_mid.gif)">!;

if (@server_array_sorted || $total_scanned_servers) {
    # Display proper "Scanned x servers/players" depending on query type and if q_favsonly
    if ($q_favsonly && $q_master ne "Local Cache") {
	print "Scanned $fav_count Quake 4 Servers / $total_scanned_players Players";
    } else {
	print "Scanned $total_scanned_servers Quake 4 Servers / $total_scanned_players Players";
    }
} else {
    print "&nbsp;";
}

print qq!</td>
    <td style="width:8;background-image:url($ImageURL/browser_icons/browser_resultsbar_right.gif)">&nbsp;</td>
    </tr>
    </table>
    <table border="0" cellpadding="0" cellspacing="0" class="querystats" style="padding:2px">
    <tr>
    <td width="75%" align="center"><\!-- good place for ads -->&nbsp;</td>
    <td align="right" valign="top">
    <form method="post" action="q4mon-browser.pl" name="query4">
    <input type="image" value="CLEAR RESULTS" src="$ImageURL/buttons/clear_sorting.gif" id="clearsorting" onMouseOver="MM_swapImage('clearsorting','','$ImageURL/buttons/clear_sorting_mover.gif',1)" onMouseOut="MM_swapImgRestore()" />
    <input name="browser_func" type="hidden" value="CLEAR RESULTS" />
    </form><div align="left">!;

if (@server_array_sorted) {
    print "<img src=\"$ImageURL\/misc_icons\/arrow.gif\" alt=\"->\" \/> Showing: <b>$displayed_servers_cnt</b> servers / <b>$displayed_players_cnt</b> players<br \/>"
}

# Print Cache file info
if ($browser_cache && -e $browser_cache && $q_master eq "Local Cache" || $q_master_search eq "Local Cache") {
    &getcachelastupdate;
    if (@server_array_sorted) {
	print "<img src=\"$ImageURL\/misc_icons\/arrow.gif\" alt=\"->\" \/> Results are <b>$cache_updated</b> old";
    }
}

print qq!</div></td>
    </tr>
    </table>
    !;

if (!$browser_func || $browser_func eq "CLEAR RESULTS") {
    # Print default 'welcome' for initial start or clear results
    print qq!
    <div class="defaultcontainer" align="center">!;

    if (@quake4servers) {
	print qq!
	    <div align="right" style="padding-right:10px"><div align="right"><img src="$ImageURL\/misc_icons/favs.gif" border="0" alt="favs" /> <b><a href="q4mon-spy.pl">Admin\'s Favorites</a></b></div></div>
	!;
    }

    print qq!<div align="left" style="width:100%;border-bottom:1px solid $browser_tbl_brd;"><b>- Overview:</b></div><br />
        <table border="0" cellpadding="0" cellspacing="0" class="statuswindow">
          <tr>
	    <td valign="top" style="border-right: 1px solid #484e27;padding:4px">
	    <a href="http://www.qxmon.net/"><img src="$ImageURL/logo/qxmon_88x31.gif" border="0" alt="qxmon" /></a><br />
	    <a href="http://www.dev1ance.net/" target="_blank"><img src="http://www.dev1ance.net/images/linkto/dv1-88x31.gif" border="0" alt="dv1" style="margin-top:5px" /></a>
	    <div style="margin-top:10px;border-top:1px solid $browser_tbl_brd"><span class="greytext"><a href="../q3mon/q3mon-browser.pl">Switch to Q3mon</a></span></div>
	    <br /><span class="greytext">Q4mon is available to download <a href="https://github.com/Poil/qxmon" target="_blank">here</a>.</span>
	    </td>
            <td><div align="left"><span class="greytext">Q4mon est un navigateur de serveur quake 4 ainsi qu'un outil de surveillance de serveur &eacute;crit en Perl et utilisant le logiciel qstat.  Il est enti&egrave;rement web et ne requiert pas de t&eacute;l&eacute;chargement pour assumer sa fonction; en supposant que vous avez JavaScript et les cookies d'activ&eacute;s.  Vous devrez, toutefois, t&eacute;l&eacute;charger un logiciel de lancement de jeu si vous d&eacute;sirez joindre une partie depuis cette page (voir ci dessous). Le logiciel est en &eacute;volution constante, vous pouvez rencontrer al&eacute;atoirement des hoquets ou regurgitations, mais la plupart du temps elle fonctionne plut&ocirc;t bien et devrait r&eacute;pondre &agrave; vos besoins.</span><br /><br />
	    <b>Queries</b>:<br /><span class="greytext">Interroger le serveur ma&icirc;tre prend un peu de temps, mais le r&eacute;sultat sera transmis en temps r&eacute;el. Ces requ&ecirc;tes partent en timeout au bout de 60 secondes et peuvent tr&egrave;s bien &ecirc;tre tr&egrave;s longue, alors merci de patienter.  La liste 'Favorites Only' sera toutefois bien plus rapide, car vous interrogez chaque serveur individuellement plut&ocirc;t qu'interroger la liste provenant du serveur ma&icirc;tre.</span><br /><br />Pour des r&eacute;sultat plus rapide - interroger le <i>Local Cache</i>, si l'administration l'a activ&eacute;.<br />!;

    if ($browser_cache && -e $browser_cache) {
	&getcachelastupdate;
	print "<div align=\"left\">- Le Cache est ag&eacute; de <b>$cache_updated</b>.</div>";
    }

    if ($browser_custom_message) {
	print "<br \/>$browser_custom_message";
    }

    print qq!
          </div></td>
          </tr>
        </table>
	!;

    print qq!
	<br />
        <div align="left" style="width:100%;border-bottom:1px solid $browser_tbl_brd;"><b>- Monitor Servers and Favorites:</b></div><br />
        <table border="0" cellpadding="0" cellspacing="0" class="statuswindow">
	<tr>
	<td>!;

    if ($favorites[0]) {
	my $favfrmted_mon = $favorites[0];
	$favfrmted_mon =~ s/::/,/g;
	print qq!
	    <div align="center">
	    <img src="$ImageURL\/misc_icons/favs.gif" border="0" alt="favs" /> Manage Your Favorites ($fav_count)<br />
	    <table border="0" cellpadding="0" cellspacing="5"><tr><td>
	    <form name="favsubmit" method="get" action="q4mon-spy.pl">
	    <input name="quake4servers" type="hidden" value="$favfrmted_mon" />
	    <input type="Submit" name="Submit" value="Monitor Favorites" class="formobj" />
	    </form>
	    </td><td>
	    <form name="clearcookies" id="clearcookies" method="get" action="q4mon-browser.pl" onsubmit="javascript: return deleteCookie('q4favs','$cookie_path','$cookie_domain')">
	    <input type="hidden" name="browser_func" value="CLEAR RESULTS" />
	    <input type="submit" name="clearcookies" value="Remove All Favorites" class="formobj" />
	    </form></td></tr>
	    </table>
	    </div><br />!;
    } else {
	print qq!
	    <div align="center"><img src="$ImageURL\/misc_icons/favs.gif" border="0" alt="favs" /> You do not have any favorites</div><br />!;
    }
    
    print qq!
	<div align="center">
	Monitor One or More Servers <img src="$ImageURL\/misc_icons/arrow.gif" alt="->" /><br />
	<table border="0" cellpadding="0" cellspacing="0"><tr><td>
	<div align="center">
	<form name="spysubmit" method="GET" action="q4mon-spy.pl" onsubmit="javascript: return ValidateForm(this)">
	<input name="quake4servers" type="text" class="formobj" size="30" />
	<input type="Submit" name="Submit" value="Query Server" class="formobj" /></form>
	</div><br />
	* If monitoring more than one server, separate each with a comma:<br />
	<i>172.24.1.56:28004</i> or<br />
	<i>192.168.1.1:28004,somehost.com:28004,192.168.1.2:28004</i><br /><br />
	* Max number of servers/favorites to monitor has been limited to $MaxGets.
	</td></tr></table>
	</div>
	<br />
	</td>
	</tr>
	</table>
	<br />
        <div align="left" style="width:100%;border-bottom:1px solid $browser_tbl_brd;"><b>- Generate Name:</b></div><br />
        <table border="0" cellpadding="0" cellspacing="0" class="statuswindow">
	<tr><td valign="top">
	<span class="greytext">Need to test out your new binds?<br />Enter a string and have Q4mon format it with Quake 4 colors and icons.</span><br />
	<iframe src="q4mon-nm.pl" FRAMEBORDER="0" SCROLLING="NO" width="100%" height="80"></iframe>!;

    @color_example=('^0^^00 ^1^^11 ^2^^22 ^3^^33 ^4^^44 ^5^^55 ^6^^66 ^7^^77 ^8^^88 ^9^^99','^iw00^iw01^iw02^iw03^iw04^iw05^iw06^iw07^iw08^iw09^iw10','^ivce^ivcd^ifdd^ifde^ifls^iflm^irgn^idbl^igrd^isct^ipbe^idse^ipse^ifve^idm0^idm1^iarr','^2_^+_^+_^+_^+_^+_^+_^+_^+_^6_^-_^-_^-_^-_^-_^-_^-_^+_^+_^+_^+_^+_^+_^c998_^c887_^c776_^c665_^c554_^c443_^c332_^c443_^c554_^c665_^c776_^c887_^c998_');
    foreach (@color_example) {
	print "<div align=center style=font-weight:bold>",&getcolors("$_"),"</div>";
    }
    print "<br \/>";
    
	print qq!
	</td></tr>
	</table>
	</div>!;
} elsif ($browser_func eq "SHOWFINDPLAYERCLAN") {
    print qq!<div class="defaultcontainer" align="center" style="background-color:#383e1c;margin:0px;padding-top:50px;padding-bottom:50px">!;
   &printSearchBoxForm;
    print qq!</div>!;
} elsif (!@server_array_sorted) {
    # Print no results if filtered/sorted array is empty
    print qq!
    <div class="defaultcontainer" align="center">
            <table border="0" cellpadding="0" cellspacing="0" class="statuswindow">
          <tr>
	  <td style="padding:50px">!;

    if ($browser_func ne "SEARCH" && $q_favsonly && !$favorites[0]) {
	print "<b>YOU HAVEN\'T ADDED ANY SERVERS TO YOUR FAVORITES</b><br \/>(Cookies must be enabled)";
    } elsif ($browser_func ne "SEARCH" && $q_favsonly && $favorites[0]) {
	print qq!
	    <b>NO FAVORITE SERVERS WERE FOUND</b><br />This may be due to the fact that they are either offline or your search query has filtered them out<br /><br />
	    <form name="clearcookies" id="clearcookies" method="get" action="q4mon-browser.pl" onsubmit="javascript: return deleteCookie('q4favs','$cookie_path','$cookie_domain')">
	    <input type="hidden" name="browser_func" value="CLEAR RESULTS" />
	    <input type="submit" name="clearcookies" value="Remove All Favorites" class="formobj" /></form>
	    !;
    } else {
	if ($browser_func eq "SEARCH") {
	    print "<b>COULD NOT FIND ANY SERVERS WITH THAT PLAYER\/CLAN</b><br \/><br \/>Searches are case insensitive but they must be an exact match. You can however use wildcards (*)<br \><br \>ie\: Search terms for player \"CantFindMe\"<br \><i>cantfind*<br \/>*antfind*<br \/>cantfindme<\i>";
	} else {
	    print "<b>NO SERVERS WERE FOUND</b>";
	}
    }

print qq!</td>
          </tr>
        </table>
     </div>
	!;
} else {
    # Got results, print table with all server info
    print qq!
    <table border="0" cellpadding="0" cellspacing="0" class="resultstable">
                <tr>
		  <td class="serverselecttitle">&nbsp;</td>
		  <td class="favoritestitle"><img src="$ImageURL/misc_icons/favs.gif" alt="Favorites" /></td>
                  <td class="lockedtitle"><img src="$ImageURL/browser_icons/browser_locked.gif" alt="Locked" /></td>
                  <td class="dedicatedtitle"><img src="$ImageURL/browser_icons/browser_dedicated.gif" alt="Dedicated" /></td>
                  <td class="pbtitle"><img src="$ImageURL/browser_icons/browser_pb.gif" alt="PunkBuster" /></td>
                  <td class="servernametitle">SERVER NAME</td>!;

    # Color column text of sort key
    if ($q_sort eq "Ping") {
	print "<td class=\"pingtitle\" style=\"color:$sorted_txtcolor\">PING</td>";
    } else {
	print "<td class=\"pingtitle\">PING</td>";
    }
    
    if ($use_geoip) {
	if ($q_sort eq "Country") {
	    print "<td class=\"gltitle\" style=\"color:$sorted_txtcolor\" title=\"Geographic Location\">GL</td>";
	} else {
	    print "<td class=\"gltitle\" title=\"Geographic Location\">GL</td>";
	}
    } else {
	print "<td class=\"gltitle\">&nbsp;</td>";
    }

    print qq!<td class="tvtitle"><img src="$ImageURL/misc_icons/si_tv_on.gif" alt="Q4TV" /></td>!;

    if ($q_sort eq "Number of Players") {
	print "<td class=\"playerstitle\" style=\"color:$sorted_txtcolor\">PLAYERS</td>";
    } else {
	print "<td class=\"playerstitle\">PLAYERS</td>";
    }
    if ($q_sort eq "Game Type") {
	print "<td class=\"gametypetitle\" style=\"color:$sorted_txtcolor\">GAMETYPE</td>";
    } else {
	print "<td class=\"gametypetitle\">GAMETYPE</td>";
    }
    if ($q_sort eq "Map") {
	print "<td class=\"maptitle\" style=\"color:$sorted_txtcolor\">MAP</td>";
    } else {
	print "<td class=\"maptitle\">MAP</td>";
    }
    if ($q_sort eq "Mod") {
	print "<td class=\"modtitle\" style=\"color:$sorted_txtcolor\">MOD</td>";
    } else {
	print "<td class=\"modtitle\">MOD</td>";
    }

print qq!
    </tr></table>
    <form action="" method="get" name="resultsform"><input type="hidden" name="selectedserverip" /><input type="hidden" name="rowselected" value="none" />
    <div class="resultscontainer">
    <table border="0" cellpadding="0" cellspacing="0" class="resultstable" style="border-top:none;">
    !;

foreach (@server_array_sorted) {
    @_ = split(/,,/,$_);

    #reset players_final
    $players_final="";
    # Make these element vars readable
    my $server_address_final = $_[1];
    my $server_hostname_final = $_[2];
    my $server_map_final = "\L$_[3]";
    my $server_currentplayers_final = $_[4];
    my $server_maxplayers_final = $_[5];
    my $server_ping_final = $_[6];
    my $server_usepass_final = $_[7];
    my $server_dedicated_final = $_[8];
    my $server_gametype_final = $_[9];
    my $server_punkbuster_final = $_[10];
    my $server_pure_final = $_[11];
    my $server_mod_final = $_[12];
    # For popup
    my $server_timelimit_final = $_[13];
    my $server_fraglmit_final = $_[14];
    my $server_tv_final = $_[22];

    # If this is a Q4TV server, replace:
    # server_maxplayers_final with server_ri_maxviewers
    # server_currentplayers_fnal with server_ri_numviewers
    #
    # NOTE: this server may display in the browser list even if no one is connected to the tv server.
    # This will only occur if the actual (non-q4tv) server is populated.
    if ($server_tv_final) {
	$server_maxplayers_final = $_[24];
	$server_currentplayers_final = $_[23];
    }

    if (!$_[15]) {
	$server_teamdamage_final = "No";
    } else {
	$server_teamdamage_final = "Yes";
    }
    if (!$_[16]) {
	$server_si_fps_final = "Unknown";
    } else {
	$server_si_fps_final = "$_[16]";
    }
    if (!$_[17]) {
	$server_pure_final = "No";
    } else {
	$server_pure_final = "Yes";
    }
    if (!$_[18]) {
	$server_spectators_final = "No";
    } else {
	$server_spectators_final = "Yes";
    }

    if ($_[19] eq "win") {
	$server_os_final = 'Windows';
    } elsif ($_[19] eq "linux") {
	$server_os_final = 'Linux / UNIX';
    } else {
	$server_os_final = 'Unknown';
    }

    if ($_[20]) {
	$server_country_final = $_[20];
    } else {
	$server_country_final = 'Unknown Country';
    }

    # get geoip data
    if ($use_geoip) {
	@gin = split(/:/, $server_address_final);

	# Get ISP
	if ($gi3) {
	    $server_isp = $gi3->org_by_name("$gin[0]");	
	}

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

	# Format isp for popup (if exists)
	if ($server_isp) {
	    $server_isp = "<br \/>ISP: $server_isp";
	} else {
	    $server_isp = "";
	}

    } else {
	$server_city = '&nbsp;';
	$server_region = '&nbsp;';
	$server_isp = '';
    }
    
    # Set mod image if exists
    $server_mod_image = "";
    $server_mod_image = "\L$server_mod_final";
    $server_mod_image =~ s/^(.*?)\s.*$/\1.gif/;
    if (-e "$ImageURL\/mods\/${server_mod_image}") {
	$server_mod_image = "<img src=$ImageURL\/mods\/${server_mod_image} alt=$server_mod_final \/>";
    } else {
	$server_mod_image = "";
    }

    #Remove .map$ (some servers return this (?)
    $server_map_final =~ s/.map$//i;
    $server_map_final =~ s/\.pk4$//;
    # Set a map image
    $mapimg=&getmapimg($server_map_final);
    # remove mp/ or similar from map name
    $server_map_final =~ s/^.*?\/(.*)/\1/i;
    # Get the country flag if geoip is enabled
    if ($use_geoip) {
	$flag = &getgiflag($server_address_final);
    } else {
	$flag = "&nbsp;";
    }
    # Get color formatting for server name
    $hostname_colored = &getcolors("$server_hostname_final");
    # Set a new var with double quotes remoted to pass in javascript layer
    $hostname_colored_js = $hostname_colored;
    $hostname_colored_js =~ s/\"//g;
    $hostname_colored_js =~ s/\'//g;
    $hostname_colored_js =~ s/\\//g;
    # Format player colors
    for (split(/~,~/,$players_hash{"$server_address_final"})) {
	split/,,/;
	$_[0]=&getcolors("$_[0]");
	$players_final=$players_final.$_[0]."<br \/>";
    }
#    $players_final = &getcolors("$players_final");
    $players_final =~ s/\"//g;
    $players_final =~ s/\'//g;


    # Is this a favorite server?
    my $favfound=0;
    for (split(/::/, $favorites[0])) {
	if ($server_address_final eq "$_") {
	    $favfound=1;
	    last; #exit foreach loop
	}
    }
    
    print qq!<tr id="server_row_highlight$row_number" onClick="setselectcheck(this,'$row_number','click','$server_address_final','$hostname_colored_js')" onMouseover="setselectcheck(this,'$row_number','over','$server_address_final')" onMouseout="setselectcheck(this,'$row_number','out','$server_address_final')">\n!;

    ### Enter Server Values in table columns ###

    print "<td class=\"serverselect\"><input type=\"radio\" id=\"server_row_check$row_number\" name=\"r\" value=\"$server_address_final\" \/></td>\n";

    # Favorites
    if ($favfound) {
	print "<td class=\"favorites\"><img src=\"$ImageURL/misc_icons/favs.gif\" alt=\"Favorites\" \/></td>\n";
    } else {
	print "<td class=\"favorites\">&nbsp;</td>\n";
    }

    # Locked Server?
    if ($server_usepass_final) {
	print "<td class=\"locked\"><img src=\"$ImageURL/browser_icons/browser_locked.gif\" alt=\"Locked\" \/></td>\n";
    } else {
	print "<td class=\"locked\">&nbsp;</td>\n";
    }

    # Dedicated?
    if ($server_dedicated_final) {
	print "<td class=\"dedicated\"><img src=\"$ImageURL/browser_icons/browser_dedicated.gif\" alt=\"Dedicated\" \/></td>\n";
    } else {
	print "<td class=\"dedicated\">&nbsp;</td>\n";
    }

    # Punkbuster?
    if ($server_punkbuster_final) {
	print "<td class=\"pb\"><img src=\"$ImageURL/browser_icons/browser_pb.gif\" alt=\"PunkBuster\" \/></td>";
    } else {
	print "<td class=\"pb\">&nbsp;</td>";
    }

    
    # Fixes (remove quotes from passed vars)
    $players_final =~ s/(\"|\')//g; 
    $server_city =~ s/(\"|\')//g;
    $server_isp =~ s/(\"|\')//g;   

    print qq!
	<td class="servername" onMouseover="popup('$server_address_final','$server_map_final','$server_timelimit_final','$server_fraglmit_final','$server_teamdamage_final','$server_si_fps_final','$server_pure_final','$server_spectators_final','$mapimg','$server_os_final','$flag','$server_country_final','$players_final','$server_city','$server_region','$server_isp','$server_mod_image')" onMouseout="removeBox()">
	<a href="./q4mon-spy.pl?$server_address_final">$hostname_colored</a></td>
    !;

    # Ping
#    $sorted_bgcolor_final = &SetSortedBgColor("Ping");
    if ($server_ping_final > 300) {
	print "<td class=\"ping\"><span style=\"color:$server_full_color;font-weight:bold;\">$server_ping_final</span></td>\n";
    } else {
	print "<td class=\"ping\">$server_ping_final</td>\n";
    }
    
    # Geographic location
    print "<td class=\"gl\" title=\"$server_country_final\">$flag</td>\n";

    # si_tv
    if ($server_tv_final) {
	print "<td class=\"tv\" title=\"Q4TV\"><img src=\"$ImageURL\/misc_icons\/si_tv_on.gif\" alt=\"Q4TV\" \/></td>\n";
    } else {
	print "<td class=\"tv\">&nbsp;</td>";
    }


    # Current Players / Max Players
#    $sorted_bgcolor_final = &SetSortedBgColor("Number of Players");
    if ($server_maxplayers_final >= $server_currentplayers_final) {
	print "<td class=\"players\"><span style=\"color:$server_full_color;font-weight:bold;\">$server_maxplayers_final / $server_currentplayers_final</span></td>\n";
    } else {
	print "<td class=\"players\">$server_maxplayers_final / $server_currentplayers_final</td>\n";
    }
    
    # GameType
#    $sorted_bgcolor_final = &SetSortedBgColor("Game Type");
    print "<td class=\"gametype\">$server_gametype_final</td>\n";

    # Map
#    $sorted_bgcolor_final = &SetSortedBgColor("Map");
    print "<td class=\"map\">$server_map_final</td>\n";

    # Mod?
    #-- If !gamename set value to 'none'
    if (!$server_mod_final || $server_mod_final =~ /^baseQUAKE4-1$/i) {
	$server_mod_final = "&nbsp;";
    } else {
	# Get mod url if exists
	my $server_mod_url=&getmodurl("$server_mod_final");
	if ($server_mod_url) {
	    $server_mod_final = "<a href=\"$server_mod_url\" target=\"_blank\"><font color=\"$browser_modcolor\">$server_mod_final</font></a>";
	} else {
	    $server_mod_final = "<font color=\"$browser_modcolor\">$server_mod_final</font>";
	}
    }

#   $sorted_bgcolor_final = &SetSortedBgColor("Mod");
    print "<td class=\"mod\">$server_mod_final</td>\n";

    print "</tr>\n";

    # row_number for mouse over/click colors
    $row_number++;
}

print qq!
       </table>
          </div></form>
	!;
}

print qq!
    <table border="0" cellspacing="0" cellpadding="0" class="footer">
    <tr>
    <td colspan="3" id="top">
    <table width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
    <td valign="top">
!;

# If we have results, show the join server button
if (@server_array_sorted) {
print qq!
		      <table border="0" cellspacing="0" cellpadding="0">
                      <tr>
		      <td colspan="3" align="left" class="serverlayer"><div id="serverselectlayer" style="text-align:center;">No Server Selected</div></td></tr><tr>
		      <td style="padding-top:5px" valign="top">
                    <input name="browser_func" type="image" value="JOIN SERVER" src="$ImageURL/buttons/join_server.gif" id="joinserver" onMouseOver="MM_swapImage('joinserver','','$ImageURL/buttons/join_server_mover.gif',1)" onMouseOut="MM_swapImgRestore()" onClick="joinserver()" /></td><td align="right" style="padding-top:5px">
                  <form method="get" name="launcherform" action="">
                    <select name="q_launcher" class="formobj" id="q_launcher">
                      <option value="select" selected>Select a launcher</option>
                      <option value="divider">-------------------------------</option>
		      <option value="Qtracker">Qtracker - www.qtracker.com</option>
                      <option value="HLSW">HLSW - www.hlsw.net</option>
                      <option value="KQUERY">KQUERY - www.kquery.com</option>
		      <option value="XFIRE">XFIRE - www.xfire.com</option>
		      </select><br />!;

if ($instantconnect) {
    print qq!<label>Instant Connect <input type="checkbox" name="instantconnect" id="instantconnect" checked onClick="javascript: setCookie('q4instantconnect','$cookie_expire','$cookie_path','$cookie_domain')" /></label>!;
} else {
    print qq!<label>Instant Connect <input type="checkbox" name="instantconnect" id="instantconnect" onClick="javascript: setCookie('q4instantconnect','$cookie_expire','$cookie_path','$cookie_domain')" /></label>!;
}

print qq!       </form></td>
                      </tr>
                    </table>!;
}
# Add to Find Player/clan button
print qq!
    </td>
    <td valign="top" align="right">
    <form method="get" action="q4mon-browser.pl" name="query2">
    <input type="image" value="SHOWFINDPLAYERCLAN" src="$ImageURL/buttons/find_player.gif" id="findplayerclan" onMouseOver="MM_swapImage('findplayerclan','','$ImageURL/buttons/find_player_mover.gif',1)" onMouseOut="MM_swapImgRestore()" />
    <input name="browser_func" type="hidden" value="SHOWFINDPLAYERCLAN" />!;
#Print hidden fields for submit
&genHiddenFields("showfindplayerclan");
print '</form>';

if (@server_array_sorted) {
    print qq!
	<div id="favoritebutton"><input type="image" name="browser_func" value="ADD TO FAVORITES" src="$ImageURL/buttons/add_to_fav.gif" id="addtofavs" onMouseOver="MM_swapImage('addtofavs','','$ImageURL/buttons/add_to_fav_mover.gif',1)" onMouseOut="MM_swapImgRestore()" onClick="javascript: setCookie('q4favs','$cookie_expire','$cookie_path','$cookie_domain')" style="margin-top:3px" /></div>!;

# Print page generation time if we have results
    if (@server_array_sorted) {
	if ($use_hires) {
	    printf "<div class=\"generatedtime\">Server listing time: <b>%.3f</b> sec.</div>",((Time::HiRes::time()) - $stime);
	} else {
	    print '<div class=\"generatedtime\">Server listing time: <b>',(time() - $stime),'</b> sec.</div>';
	}
    }
}
print qq!</td>
    </tr>
    </table>
        </td>
            </tr>
                <tr>
                  <td id="tl" valign="bottom"><span style="margin-left:120px;color:#606060"><b>MULTIPLAYER - GAME BROWSER</b></span><br /><br /></td>
    <td id="tm">&nbsp;</td>
    <td id="tr">&nbsp;</td>
                </tr>
                <tr>
                  <td colspan="3" id="tb">&nbsp;</td>
                </tr>
              </table></td>
          </tr>
        </table>
    <table cellpadding="0" cellspacing="0" border="0" style="background-color:#282b15;padding:4px;border: 1px solid #000000;width:100%;"><tr><td><\!-- good place for ads -->&nbsp;</td><td align="right">
    Q4mon v$version by slackX<br /><a href="http://www.dev1ance.net/" target="_blank">http://www.dev1ance.net/</a><br />Source: <a href="https://github.com/Poil/qxmon" target="_blank">github.com/Poil/qxmon</a>
    </td></tr></table>
    </td>
    </tr>
  </table>
</center>
<script type="text/javascript">
    initThis();
</script>
</BODY>
</HTML>
!;

exit;

sub select_mod {
    my @mod;
    foreach (@server_array_sorted) {
        @_ = split(/,,/,$_);
        push(@mod,$_[11]);
    }
    my @uniq = keys %{{ map { $_ => 1 } @mod }};

print length(@uniq);
    print '<select name="q_mod" id="q_mod">';
    for ($i=0; $i<length($uniq); $i++) {
        print '<option value="'.$uniq[$i].'">'.$uniq[$i].'</option>';
    }
    print '</select>';
}

sub getcolors {
    my $playercolor_red='#FF0000';
    my $playercolor_green='#00FF00';
    my $playercolor_yellow='#FFFF00';
    my $playercolor_blue='#0000FF';
    my $playercolor_cyan='#00FFFF';
    my $playercolor_magenta='#FF00FF';
    my $playercolor_white='#FFFFFF';
    my $playercolor_black='#000000';

    # Reset vars
    my ($skip,$gotcaret,$hexcolor,$gotcolor);
    my $colorized_str="<font color=$playercolor_white>";

    my $ctext = $_[0];
    # sub < and > to &gt; &lt;
    $ctext =~ s/>/&gt;/s;
    $ctext =~ s/</&lt;/s;

    my $gamename = $_[1];
    if ($gamename eq "osp" || $gamename eq "excessiveplus") {
        #remove ^x color values
        $ctext =~ s/\^[xX]\w\w\w\w\w\w//g;
        $ctext =~ s/\^[nN]//g;
        $ctext =~ s/\^[fF]//g;
        $ctext =~ s/\^[bB]//g;
    }

    for ($i=0;$i<length($ctext);$i++) {
        if (!$skip) {
            $currentchar=substr($ctext,$i,1);
            $nextchar=substr($ctext,($i+1),1);

            if ($currentchar =~ /\^/ && $nextchar =~ /\^/) {
                # double ^^, write ^ and skip to next ^
                $colorized_str="$colorized_str"."$currentchar";
                next;
            } elsif ($currentchar =~ /\^/) {
                $skip="1";
                $gotcolor="1";
                $colorchar=$nextchar;
                $colorchar_ord=ord($colorchar);
                $colorchar_ord=$colorchar_ord%8;
                next;
            } else {
                if ($gotcolor) {
                    # We have a color tag.  Lets give it hex colors.
                    $hexcolor="";
                    # Set the hex colors
                    if ($colorchar_ord =~ /^0$/) {
                        $hexcolor=$playercolor_black;
                    } elsif ($colorchar_ord =~ /^1$/) {
                        $hexcolor=$playercolor_red;
                    } elsif ($colorchar_ord =~ /^2$/) {
                        $hexcolor=$playercolor_green;
                    } elsif ($colorchar_ord =~ /^3$/) {
                        $hexcolor=$playercolor_yellow;
                    } elsif ($colorchar_ord =~ /^4$/) {
			$hexcolor=$playercolor_blue;
                    } elsif ($colorchar_ord =~ /^5$/) {
                        $hexcolor=$playercolor_cyan;
                    } elsif ($colorchar_ord =~ /^6$/) {
                        $hexcolor=$playercolor_magenta;
                    } else {
                        $hexcolor=$playercolor_white;
                    }

                    $colorized_str=$colorized_str."</font><font color\=$hexcolor>$currentchar";
		    $currentchar =~ s/</&lt;/g;
                    $currentchar =~ s/>/&gt;/g;
                    $gotcolor=0;
                } else {
                    # No color tag.  Just print character to colorized_str
		    $currentchar =~ s/</&lt;/g;
                    $currentchar =~ s/>/&gt;/g;
                    $colorized_str=$colorized_str."$currentchar";
                }
            }
        } else { # if (!skip) end
            $skip=0;
        }
    }
    # Close the <font> tag
    $colorized_str=$colorized_str.'</font>';

    # phew.  That was not very fun.
    return ("$colorized_str");
}


sub stripcolors {
    # osp tags
    $_[0] =~ s/\^[xX]\w\w\w\w\w\w//g;
    $_[0] =~ s/\^[nN]//g;
    $_[0] =~ s/\^[fF]//g;
    $_[0] =~ s/\^[bB]//g;

    # Remove all coloring tags
    $_[0] =~ s/\^\d//g;
    $_[0] =~ s/\^\S//g;
  
    return("$_[0]");
}

sub ReadParse {
    local (*in) = @_ if @_;
    local ($i, $key, $val);

        # Read in text
    if ($ENV{'REQUEST_METHOD'} eq "GET") {
	$in = $ENV{'QUERY_STRING'};
    } elsif ($ENV{'REQUEST_METHOD'} eq "POST") {
	read(STDIN,$in,$ENV{'CONTENT_LENGTH'});
    }

        # Read in query from ISINDEx
    if ($ENV{'HTTP_SEARCH_ARGS'} ne "") {
	$in = $ENV{'HTTP_SEARCH_ARGS'};
    }

    @in = split(/&/,$in);
    foreach $i (0 .. $#in) {
	# Convert plus's to spaces
	$in[$i] =~ s/\+/ /g;

	# Split into key and value.
	($key, $val) = split(/=/,$in[$i],2);          # splits on the first =.

	# Convert %XX from hex numbers to alphanumeric
	$key =~ s/%(..)/pack("c",hex($1))/ge;
	$val =~ s/%(..)/pack("c",hex($1))/ge;

	# Associate key and value
	$in{$key} .= "\0" if (defined($in{$key}));    # \0 is the multiple separator
	$in{$key} .= $val;

    }

    return length($in);
}

sub FilterBrowserResults {
    @_ = split(/,,/,$temp_element_value);

    # If we're searching skip filters
    if ($browser_func eq "SEARCH") {
	goto FILTEREND;
    }

    # Filter Favorites
    if ($q_favsonly) {
	my $favfound=0;
	my $temp_serverip = $_[1];
	foreach (split(/::/,$favorites[0])) {
	    if ($temp_serverip eq $_) {
		$favfound=1;
		goto FAVFOUND;
	    }
	}
	# Is this a favorite?
	unless ($favfound) {
	    # NO
	    goto ENDFILTERSUB;
	}
      FAVFOUND:
    }

#    FILTER Protocol
    unless ($q_protocol eq $_[17]) {
	goto ENDFILTERSUB;
    }

    # FILTER GAMETYPE
    unless ($q_gametype eq "ALL"){

	# Convert selected gametype to numerical value for g_gametype
	if ($q_gametype_ eq 'DM') {
	    $gametype_converted = "0";
	} elsif ($q_gametype eq 'Tourney') {
	    $gametype_converted = "1";
	} elsif ($q_gametype eq 'TDM') {
	    $gametype_converted = "3";
	} elsif ($q_gametype eq 'CTF') {
	    $gametype_converted = "4";
	}
	
	unless (($gametype_converted eq "$_[8]") || (!$gametype_converted && !$_[8])) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER MAP
    if ($q_map) {
	# remove mp/ from mapname
	$_[3] =~ s/^mp\///;
	$_[3] =~ s/.map$//;
	unless ($_[3] =~ /^$q_map_search$/i) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER MOD
    if ($q_mod) {
	unless ($_[11] =~ /^$q_mod_search$/i) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER COUNTRY
    if ($q_country) {
	unless ($_[16] =~ /^$q_country_search$/i) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER EMPTY
    if (!$q_showempty && $_[5] == "0") {
	goto ENDFILTERSUB;
    }

    # FILTER FULL
    if (!$q_showfull && $_[5] >= $_[4]) {
	goto ENDFILTERSUB;
    }

    # FILTER LOCKED
    if (!$q_showlocked && $_[7] == "1") {
	goto ENDFILTERSUB;
    }

    # FILTER PUNKBUSTER
    if ($q_pbonly && $_[9] != "1") {
	goto ENDFILTERSUB;
    }

    # FILTER PURE
    if ($q_pureonly && $_[10] != "1") {
	goto ENDFILTERSUB;
    }

  FILTEREND:

    # Load Server info into final array
    push(@server_array, "$temp_element_value");
    # Add 1 to filtered counter
    $displayed_servers_cnt++;
    $displayed_players_cnt=$displayed_players_cnt + $_[5];
    
  ENDFILTERSUB:
    $temp_element_value = "";
}

sub getcachelastupdate {
    # Calculate when cache was last updated
    $now = time();
    $mtime = (stat "$browser_cache")[9];
    
    if (int (($now - $mtime)/60) < 1) {
        our $cache_updated=($now - $mtime)." seconds";
    } else {
        if (int (($now - $mtime)/60) == 1) {
            our $cache_updated=int (($now - $mtime)/60)." minute";
        } else {
            our $cache_updated=int (($now - $mtime)/60)." minutes";
        }
    }
}

sub SetSortedBgColor {
    if ($_[0] eq "$q_sort") {
	$sorted_bgcolor_final = $sorted_bgcolor;
    } else {
	$sorted_bgcolor_final = '';
    }

    return ("$sorted_bgcolor_final");
}

sub getmapimg {
    # Sets a map image name
    if ($_[0]) {
        $mapimg = "$ImageURL\/maps\/$_[0].jpg";
        if (! -e $mapimg) {
            $mapimg = "$ImageURL\/q3mon_noimage.jpg";
        }
    } else {
        $mapimg = "$ImageURL\/q3mon_noimage.jpg";
    }
    return ("$mapimg");
}

sub getgiflag {
    # Sets a country flag
    @_ = split(/:/, $_[0]);
    unless ($_[0] =~ /[aA-zZ]/g) {
	$flag = $gi->country_code_by_addr("$_[0]").'.gif';
    } else {
	$flag = $gi->country_code_by_name("$_[0]").'.gif';
    }
    $flag = lc(substr($flag,0,2).'.gif');
    #$flag = "\L$flag";
    #if (! -e "$ImageURL/flags/$flag") {
    #    $flag = 'unknown.gif';
    #}

    $flag = "<img src=$ImageURL/flags/$flag>";
    return "$flag";
}

sub formatversion {
    # Formats si_version string
    if ($_[0] =~ /^Q3.*$/) {
	$version =~ s/^Q3 (.*?\s).*$/\1/;
    } else {
	$version = 'Unknown';
    }
    return $version;
}

sub formatos {
    # Gets OS from version string
    $server_os = $_[0];
    $server_os =~ s/^.*(win|linux).*$/\1/;
    return $server_os;
}

sub formatgametype {
    my $gametype = $_[0];
    
    if ($gametype eq "0") {
	$gametype = "0 (DM)";
    } elsif ($gametype eq "1") {
	$gametype = "1 (Tourney)";
    } elsif ($gametype eq "3") {
	$gametype = "3 (TDM)";
    } elsif ($gametype eq "4") {
	$gametype = "4 (CTF)";
    } else {
	$gametype = "$_[0] (Unknown)";
    }

    return $gametype;
}

sub getCookies {
    my(%cookies);
    foreach (split (/; /,$ENV{'HTTP_COOKIE'})){
        my($key) = split(/=/, $_);
        $cookies{$key} = substr($_, index($_, "=")+1);
    } 
    return(%cookies);
}

sub setCookie {
    my($name, $val, $cookie_expire, $cookie_path, $cookie_domain, $secure) = @_;

    print("Set-Cookie: ");
    print("$name=$val, expires=$cookie_expire, path=$cookie_path, domain=$cookie_domain");
    print(", $secure") if defined($secure);
    print("\n");
}

sub parseQueryResults {
    if ($_[0] eq "GET NEW LIST") {
	# Should we use results list file or query on-the-fly?
	if ($q_master eq "Local Cache") {
	    open (HAN, "< $browser_cache") || die "Error opening $browser_cache: $!\n";
	    foreach (<HAN>) {
		chomp;
		push(@query_results, h($_));
	    }
	    close (HAN);
	} else {
	    if ($q_favsonly) {
		# No need to wait for entire master list to find a few favorites.
		# Lets do individual queries.
		foreach (split(/::/,$favorites[0])) {
		    my @temp_query=map { h($_) } split (/\n/,`$QstatPath -timeout 60 -htmlmode -carets -nh -cn -tsw -u -R -P -q3s @{[qsafe($_)]} -raw ,,`);
		    foreach (@temp_query) {
			push(@query_results, h($_));
		    }
		    # Add empty element to emulate -q3m query
		    push(@query_results, "");
		}
	    } else {
		@query_results = map { h($_) } split (/\n/,`$QstatPath -timeout 60 -htmlmode -carets -nh -cn -tsw -u -R -P -q3m,@{[qsafe($q_protocol)]} @{[qsafe($q_master)]} -raw ,,`);
	    }
	}
    } elsif ($_[0] eq "SEARCH") {
	@temp_list=();
	# Should we use results list file or query on-the-fly?
	if ($q_master_search eq "Local Cache") {
	    open (HAN, "< $browser_cache") || die "Error opening $browser_cache: $!\n";
	    @temp_list = map { h($_) } <HAN>;
	    close (HAN);
	} else {
	    @temp_list = map { h($_) } split (/\n/,`$QstatPath -timeout 60 -htmlmode -carets -nh -cn -tsw -u -R -P -q3m,@{[qsafe($q_protocol)]} @{[qsafe($q_master_search)]} -raw ,,`);
	}


	our $serverline = 1;
	our $rulesline = 0;
	our $playerline = 0;
	foreach my $temp_query_element (@temp_list) {
	    chomp;
	    @_ = split(/,,/,$temp_query_element);
	    
	    if ($_[0] eq "Q3M") {
		push(@query_results, $temp_query_element);
		push(@query_results, "");
		next;
	    }
	    
	    # Skip to next line if current line is blank
	    if ($_[1] eq "") {
		our $serverline = 1;
		our $rulesline = 0;
		our $playerline = 0;
		next;
	    }

	    if ($serverline && $_[0] eq "Q3S") {
		# New server, did we find a search match on the last?  Add it to @query_results if so.
		if ($search_match) {
		    $search_match=0;
		    push(@query_results, $temp_query_info,$temp_query_rules);
		    foreach (@temp_query_players) {
			push(@query_results, $_);
		    }
		    push(@query_results, "");
		    @temp_query_players=();
		} else {
		    @temp_query_players=();
		}

		if (!$_[5]) {
		    $populated_server=0;
		} else {
		    $populated_server=1;
		    # temp server info string to add to @query_results if search returns a result 
		    $temp_query_info = $temp_query_element;
		}

		our $serverline = 0;
		our $rulesline = 1;
		our $playerline = 0;

		next;
	    }
	    
	    if ($rulesline && !$populated_server) {
		# Server is unpopulated, skip to next line.
		our $serverline = 0;
		our $rulesline = 0;
		our $playerline = 1;
		next;
	    } elsif ($rulesline) {
		our $serverline = 0;
		our $rulesline = 0;
		our $playerline = 1;
		# temp server rules string to add to @query_results if search returns a result 
		$temp_query_rules = $temp_query_element;
		next;
	    }
	    
	    if ($playerline && $populated_server) {
		# Add number of currentplayers to total scanned
                $total_scanned_players++;
		# Make a list for all the players in case it needs to be added to main array
		push(@temp_query_players,$temp_query_element);
		if ($q_search_type eq "player") {
		    our $serverline = 0;
		    our $rulesline = 0;
		    our $playerline = 1;
		    $playername_stripped = &stripcolors("$_[0]");
		    if ($playername_stripped && $playername_stripped =~ /^$q_search_string_search$/i) {
			$search_match=1;
			next;
		    }
		}
	    }
	}
    }
    @temp_list=();
}

sub genHiddenFields {
    print qq!
	<input name="q_protocol" type="hidden" value="$q_protocol">
	<input name="q_gametype" type="hidden" value="$q_gametype">
	<input name="q_map" type="hidden" value="$q_map">
	<input name="q_master" type="hidden" value="$q_master">
	<input name="q_showempty" type="hidden" value="$q_showempty">
	<input name="q_showfull" type="hidden" value="$q_showfull">
	<input name="q_showlocked" type="hidden" value="$q_showlocked">
	<input name="q_pureonly" type="hidden" value="$q_pureonly">
	<input name="q_pbonly" type="hidden" value="$q_pbonly">
	<input name="q_favsonly" type="hidden" value="$q_favsonly">
	<input name="q_mod" type="hidden" value="$q_mod">
	<input name="q_country" type="hidden" value="$q_country">
	!;
    if ($_[0] eq "search") {
	print qq!<input name="q_sort" type="hidden" value="">!;
    } elsif ($_[0] eq "showfindplayerclan") {
	print qq!<input name="q_sort" type="hidden" value="$q_sort">!;
    }
}

sub printSearchBoxForm {
# Print the Search Player/Clan form
print qq!<form method="post" action="q3mon-browser.pl" name="query3">
          <table width="387" border="0" cellspacing="0" cellpadding="0" class="search">
      <tr>
        <td><table width="100%" border="0" cellpadding="0" cellspacing="0">
          <tr>
          <td width="18" height="14" background="images_q3mon/bg/find_tl.gif">&nbsp;</td>
            <td width="265" style="padding-left:5px;font-weight:bold;font-size:110%;">FIND PLAYER</td>
            <td width="13" height="14" background="images_q3mon/bg/find_tr.gif">&nbsp;</td>
            <td bgcolor="#590600">&nbsp;</td>
          </tr>
        </table>
          <table width="100%" border="0" cellpadding="0" cellspacing="0" id="optionbutrow">
            <tr>
              <td style="padding-left:20px">SEARCH FOR PLAYER:
              <td><input name="q_search_type" type="hidden" value="player">&nbsp;</td>
            </tr>
          </table>
          <table width="100%" border="0" cellpadding="0" cellspacing="0" id="textboxrow">
            <tr>
              <td onclick="document.query3.textbox.focus()"><input name="q_search_string" type="text" id="textbox" size="25"></td>
            </tr>
          </table>
          <table width="100%" height="57" border="0" cellpadding="0" cellspacing="0" id="buttonrow">
            <tr>
              <td width="32"><table width="32" border="0" cellspacing="0" cellpadding="0">
                <tr>
                <td id="buttonrowtl">&nbsp;</td>
                </tr>
                <tr>
                <td id="buttonrowbl">&nbsp;</td>
                </tr>
              </table></td>
              <td width="355"><table border="0" cellpadding="0" cellspacing="0" id="buttonrowright">
                <tr>
                <td><input type="image" value="SEARCH" src="$ImageURL/buttons/search_button.gif" id="searchbutton" onMouseOver="MM_swapImage('searchbutton','','$ImageURL/buttons/search_button_mover.gif',1)" onMouseOut="MM_swapImgRestore()"></td><td align="center">
<select name="q_master_search" class="formobj" tabindex="11">\n!;
# Write Master Listbox for FIND PLAYER/CLAN
if ($browser_cache && -e $browser_cache) {
    @temp_list=('Local Cache','master.quake3.fr','master.ioquake3.org','master.maverickservers.com','master.cromctf.com','monster.idsoftware.com','master3.idsoftware.com');
} else {
    @temp_list=('master.quake3.fr','master.ioquake3.org','master.maverickservers.com','master.cromctf.com','monster.idsoftware.com','master3.idsoftware.com');
}



foreach (@temp_list) {
    my $selected = "";
    if ($_ eq "$q_master_search") {
	$selected = "selected";
    }
    print "<option value=\"$_\" $selected>$_</option>";
    $selected="";
}
print qq!</select><input name="browser_func" type="hidden" value="SEARCH">
    </td>
    </tr>
    </table></td>
    </tr>
    </table>
    <div align="right"><span class="greytext">EXACT matches only<br /><i>wildcards (*) may be used</i></span></div>
    </td>
    </tr>
    </table>!;
&genHiddenFields("search");
print qq!</form>!;
}

sub getmodurl {
    # return url value to a mod if it exists in config
    my $server_mod_final=$_[0];
    my $server_mod_url="";

    foreach (keys %mod_url) {
	$server_mod_final=quotemeta("$server_mod_final");
	if ($_ =~ /^$server_mod_final$/i) {
	    $server_mod_url=$mod_url{$_};
	    last;
	}
    }

    return("$server_mod_url");
}

return 1;

# Only hostnames, ip:port and protocol numbers may reach the shell (blocks command injection).
sub qsafe { my $v = shift; return (defined $v && $v =~ /\A[A-Za-z0-9.:-]+\z/) ? $v : q{""}; }

# HTML-escape a value before it is written into a page (blocks XSS). Entities
# already produced by qstat -htmlmode are left alone, so escaping twice is harmless.
sub h {
    my $v = shift;
    return '' unless defined $v;
    $v =~ s/&(?![#a-zA-Z0-9]+;)/&amp;/g;
    $v =~ s/</&lt;/g;
    $v =~ s/>/&gt;/g;
    $v =~ s/"/&quot;/g;
    $v =~ s/'/&#39;/g;
    return $v;
}

# Server rules become Perl variables (${$var_name} = ...). A game server must not
# be able to overwrite these settings, several of which are printed inside JavaScript.
our %qx_protected = map { $_ => 1 } qw(
    background_row_active background_row_blue background_row_marine background_row_red
    background_row_spec background_row_strogg browser_cache browser_custom_message
    browser_def_rowcolor browser_mo_highlight browser_modcolor browser_onclick_selected
    browser_tbl_brd cookie_domain cookie_path cookie_expire geoip_city_dat geoip_isp_dat
    highlight_row highlight_row_active highlight_row_blue highlight_row_marine
    highlight_row_red highlight_row_spec highlight_row_strogg nametitles qx_version
    server_full_color sorted_txtcolor stylesheet use_geoip use_hires browser_func
    instantconnect
);
sub qx_rule_ok { my $n = shift; return $n =~ /\A[a-z][a-z0-9_]*\z/ && !$qx_protected{$n} && $n !~ /\Aq_/; }
1;

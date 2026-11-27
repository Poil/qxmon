sub getcolors {
    # Reset vars
    my ($decred,$decgreen,$decblue,$hexcolor,$rgbcount,$skip,$isrgb);
    my $colorized_str="";
    my $isgradient="0";
    my $last_rgb_red;
    my $last_rgb_green;
    my $last_rgb_blue;
    
    $ctext = $_[0];
    # Remove ^r and ^n.  They produce empty characters in q4. why? dunno.
    $ctext =~ s/\^r//gi;
    $ctext =~ s/\^n\w//gi;
    # sub < and > to &gt; &lt;
    $ctext =~ s/>/&gt;/s;
    $ctext =~ s/</&lt;/s;
    
    # Give standard ^[0-9] tags rgb color tags
    $ctext =~ s/\^0/\^c999/g;
    $ctext =~ s/\^1/\^c900/g;
    $ctext =~ s/\^2/\^c090/g;
    $ctext =~ s/\^3/\^c990/g;
    $ctext =~ s/\^4/\^c009/g;
    $ctext =~ s/\^5/\^c099/g;
    $ctext =~ s/\^6/\^c909/g;
    $ctext =~ s/\^7/\^c999/g;
    $ctext =~ s/\^8/\^c444/g;
    $ctext =~ s/\^9/\^c000/g;    

    # Give initial color to string
    $ctext =~ s/(.*)/\^c999\1/;

    for ($i=0;$i<length($ctext);$i++) {
	if (!$skip) {
	    $currentchar=substr($ctext,$i,1);
	    $nextchar=substr($ctext,($i+1),1);
	    $nextnextchar=substr($ctext,($i+2),1);

	    if ($currentchar =~ /\^/ || $isrgb || $isgradient) {

		# Do we have a new rgb color?
		if ($currentchar eq "^" && $nextchar =~ /[cC]/) {
		    $skip=1;
		    $isrgb=1;
		    next;
		}

		# Do we have a new gradient +/-?
		if ($currentchar eq "^" && $nextchar =~ /\+/) {
		    $skip=1;
		    $isgradient="lighter";
		    next;
		} elsif ($currentchar eq "^" && $nextchar =~ /\-/) {
		    $skip=1;
		    $isgradient="darker";
		    next;
		}

		if ($isgradient) {
		    $skip=0;
		    
		    if ($isgradient eq "lighter") {
			# Add 1 to each rgb color if less than 9
			if ($last_rgb_red < 9) {
			    $decred=$last_rgb_red + 1;
			} else {
			    $decred=$last_rgb_red;
			}
			if ($last_rgb_green < 9) {
			    $decgreen=$last_rgb_green + 1;
			} else {
			    $decgreen=$last_rgb_green;
			}
			if ($last_rgb_blue < 9) {
			    $decblue=$last_rgb_blue + 1;
			} else {
			    $decblue=$last_rgb_blue;
			}
		    } else {
			# Subtract 1 from each rgb color if greater than 0
			if ($last_rgb_red > 0) {
			    $decred=$last_rgb_red - 1;
			} else {
			    $decred=$last_rgb_red;
			}
			if ($last_rgb_green > 0) {
			    $decgreen=$last_rgb_green - 1;
			} else {
			    $decgreen=$last_rgb_green;
			}
			if ($last_rgb_blue > 0) {
			    $decblue=$last_rgb_blue - 1;
			} else {
			    $decblue=$last_decblue;
			}
		    }

		    # Save rgb values in case we use gradient later
		    $last_rgb_red=$decred;
		    $last_rgb_green=$decgreen;
		    $last_rgb_blue=$decblue;

		    # de quantize RGG value
		    $decred = $decred * 28.333333333333333333333333333333;
		    $decgreen = $decgreen * 28.333333333333333333333333333333;
		    $decblue = $decblue * 28.333333333333333333333333333333;
		    
		    # Print as hex for font color
		    $hexcolor=sprintf("%2.2X%2.2X%2.2X",$decred,$decgreen,$decblue);

		    $colorized_str=$colorized_str."</font><font color=\"\#$hexcolor\">$currentchar";
		    
		    $isgradient=0;
		    next;
		}

		if ($isrgb == 1 && $currentchar =~ /[0-9]/) {
		    # Get all 3 rgb numbers
		    if ($rgbcount < 3) {
			# Get the rgb decimal values
			if ($rgbcount == 0) {
			    # RED
			    $decred=$currentchar;
			    $rgbcount++;
			    next;
			} elsif ($rgbcount == 1) {
			    # GREEN
			    $decgreen=$currentchar;
			    $rgbcount++;
			    next;
			} elsif ($rgbcount == 2) {
			    # BLUE
			    $decblue=$currentchar;
			    
			    # We got our 3 decimals, reset $isrgb and $rgbcount
			    $isrgb=0;
			    $rgbcount=0;
			    $skip=0;
			    # Calculate/format rgb value for web
			    			    
			    # Save rgb values in case we use gradient later
			    $last_rgb_red="$decred";
			    $last_rgb_green="$decgreen";
			    $last_rgb_blue="$decblue";
			    # de quantize RGG value
			    $decred = $decred * 28.333333333333333333333333333333;
			    $decgreen = $decgreen * 28.333333333333333333333333333333;
			    $decblue = $decblue * 28.333333333333333333333333333333;

			    # Print as hex for font color
			    $hexcolor=sprintf("%2.2X%2.2X%2.2X",$decred,$decgreen,$decblue);

			    $colorized_str=$colorized_str."</font><font color=\"\#$hexcolor\">";

			    $isrgb=0;
			    next;
			}
		    }
		} else { # if rgb and 0-9 END
		    # Currentchar is ^ but not used for colors.
		    $isrgb=0;
		    $colorized_str="$colorized_str"."$currentchar";
		}

	    } else { # if ^ or rgb END
		$skip=0;
		$colorized_str="$colorized_str"."$currentchar";
	    }

	} else { # if (!$skip) END
	    $skip=0;
	}

    } # for loop end	

    # Set misc icon images
    $colorized_str =~ s/\^[iI][vV][cC][eE]/<img src=\"$ImageURL\/misc_icons\/voice_on.gif\" border=\"0\" alt=\"\^ivce\" \/>/g;
    $colorized_str =~ s/\^[iI][vV][cC][dD]/<img src=\"$ImageURL\/misc_icons\/voice_off.gif\" border=\"0\" alt=\"\^ivcd\" \/>/g;
    $colorized_str =~ s/\^[iI][fF][dD][dD]/<img src=\"$ImageURL\/misc_icons\/friend_on.gif\" border=\"0\" alt=\"\^ifdd\" \/>/g;
    $colorized_str =~ s/\^[iI][fF][dD][eE]/<img src=\"$ImageURL\/misc_icons\/friend_off.gif\" border=\"0\" alt=\"\^ifde\" \/>/g;
    $colorized_str =~ s/\^[iI][fF][lL][sS]/<img src=\"$ImageURL\/misc_icons\/flag_strogg.gif\" border=\"0\" alt=\"\^ifls\" \/>/g;
    $colorized_str =~ s/\^[iI][fF][lL][mM]/<img src=\"$ImageURL\/misc_icons\/flag_marine.gif\" border=\"0\" alt=\"\^iflm\" \/>/g;
    $colorized_str =~ s/\^[iI][rR][gG][nN]/<img src=\"$ImageURL\/misc_icons\/regen.gif\" border=\"0\" alt=\"\^irgn\" \/>/g;
    $colorized_str =~ s/\^[iI][dD][bB][lL]/<img src=\"$ImageURL\/misc_icons\/doubler.gif\" border=\"0\" alt=\"\^idbl\" \/>/g;
    $colorized_str =~ s/\^[iI][gG][rR][dD]/<img src=\"$ImageURL\/misc_icons\/guard.gif\" border=\"0\" alt=\"\^igrd\" \/>/g;
    $colorized_str =~ s/\^[iI][sS][cC][tT]/<img src=\"$ImageURL\/misc_icons\/scout.gif\" border=\"0\" alt=\"\^isct\" \/>/g;
    $colorized_str =~ s/\^[iI][pP][bB][eE]/<img src=\"$ImageURL\/misc_icons\/pb.gif\" border=\"0\" alt=\"\^ipbe\" \/>/g;
    $colorized_str =~ s/\^[iI][dD][sS][eE]/<img src=\"$ImageURL\/misc_icons\/ded_server.gif\" border=\"0\" alt=\"\^idse\" \/>/g;
    $colorized_str =~ s/\^[iI][pP][sS][eE]/<img src=\"$ImageURL\/misc_icons\/locked.gif\" border=\"0\" alt=\"\^ipse\" \/>/g;
    $colorized_str =~ s/\^[iI][fF][vV][eE]/<img src=\"$ImageURL\/misc_icons\/favs.gif\" border=\"0\" alt=\"\^ifve\" \/>/g;
    $colorized_str =~ s/\^[iI][dD][mM]0/<img src=\"$ImageURL\/misc_icons\/selfkill.gif\" border=\"0\" alt=\"\^idm0\" \/>/g;
    $colorized_str =~ s/\^[iI][dD][mM]1/<img src=\"$ImageURL\/misc_icons\/telefrag.gif\" border=\"0\" alt=\"\^idm1\" \/>/g;
    $colorized_str =~ s/\^[iI][aA][rR][rR]/<img src=\"$ImageURL\/misc_icons\/arrow.gif\" border=\"0\" alt=\"\^iarr\" \/>/g;

    # Set weapon icons
    $colorized_str =~ s/\^[iI][wW]00/<img src=\"$ImageURL\/wps_iw\/gaunt.gif\" border=\"0\" alt=\"^iw00\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]01/<img src=\"$ImageURL\/wps_iw\/mg.gif\" border=\"0\" alt=\"^iw01\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]02/<img src=\"$ImageURL\/wps_iw\/sg.gif\" border=\"0\" alt=\"^iw02\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]03/<img src=\"$ImageURL\/wps_iw\/hb.gif\" border=\"0\" alt=\"^iw03\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]04/<img src=\"$ImageURL\/wps_iw\/gl.gif\" border=\"0\" alt=\"^iw04\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]05/<img src=\"$ImageURL\/wps_iw\/ng.gif\" border=\"0\" alt=\"^iw05\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]06/<img src=\"$ImageURL\/wps_iw\/rl.gif\" border=\"0\" alt=\"^iw06\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]07/<img src=\"$ImageURL\/wps_iw\/rg.gif\" border=\"0\" alt=\"^iw07\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]08/<img src=\"$ImageURL\/wps_iw\/lg.gif\" border=\"0\" alt=\"^iw08\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]09/<img src=\"$ImageURL\/wps_iw\/dm.gif\" border=\"0\" alt=\"^iw09\" \/>/g;
    $colorized_str =~ s/\^[iI][wW]10/<img src=\"$ImageURL\/wps_iw\/nl.gif\" border=\"0\" alt=\"^iw10\" \/>/g;

    # Close the <font> tag
    $colorized_str=$colorized_str.'</font>';

    # Remove unwanted starting tags
    $colorized_str =~ s/^<\/font>//;
    $colorized_str =~ s/^<font color=\"\#FFFFFF\"><\/font>//;

    # phew.  That was not very fun.
    return ("$colorized_str");
}

sub stripcolors {
    # Remove all coloring tags
    $_[0] =~ s/\^r//gi;
    $_[0] =~ s/\^n\w//gi;
    $_[0] =~ s/\^\d//g;
    $_[0] =~ s/\^\+//gi;
    $_[0] =~ s/\^\-//gi;
    $_[0] =~ s/\^i\w\w\w//gi;
    $_[0] =~ s/\^c\w\w\w//gi;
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
#    print $temp_element_value;
#    print '<br ><br>';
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

    # FILTER Protocol
    if ($q_protocol eq "Q4 Demo") {
	unless ($_[21] eq "2.64" || $_[21] eq "2.66") {
	    goto ENDFILTERSUB;
	}
    } else {
	unless ($q_protocol eq $_[21]) {
	    goto ENDFILTERSUB;
	}
    }
    # FILTER GAMETYPE
    unless ($q_gametype eq "ALL"){
	unless ($q_gametype eq $_[9]) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER MAP
    if ($q_map) {
	# remove mp/ and ra4/ from mapname
	$_[3] =~ s/^mp\///;
	$_[3] =~ s/^ra4\///;
	$_[3] =~ s/.map$//;
	unless ($_[3] =~ /^$q_map_search$/i) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER MOD
    if ($q_mod) {
	unless ($_[12] =~ /^.*$q_mod_search$.*/i) {
	    goto ENDFILTERSUB;
	}
    }

    # FILTER COUNTRY
    if ($q_country) {
	unless ($_[20] =~ /^$q_country_search$/i) {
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

    # FILTER LOCKED
    if (!$q_showtv && $_[22] == "1") {
        goto ENDFILTERSUB;
    }
    

    # FILTER PUNKBUSTER
    if ($q_pbonly && $_[10] != "1") {
	goto ENDFILTERSUB;
    }

    # FILTER PURE
    if ($q_pureonly && $_[11] != "1") {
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
        $mapimg = "$ImageURL\/$_[0].jpg";
        if (! -e $mapimg) {
            $mapimg = "$ImageURL\/q4mon_noimage.jpg";
        }
    } else {
        $mapimg = "$ImageURL\/q4mon_noimage.jpg";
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

    $flag = lc("\L".substr($flag,0,2).'.gif');
    #if (! -e "$ImageURL/flags/$flag") {
    #    $flag = 'unknown.gif';
    #}

    $flag = "<img src=$ImageURL/flags/$flag alt=country \/>";
    return "$flag";
}

sub formatversion {
    # Formats si_version string
    if ($_[0] =~ /^Quake4.*$/) {
	$si_version =~ s/^.* V(.*?\s).*$/\1/;
    } else {
	$si_version = 'Unknown';
    }
    return $si_version;
}

sub formatos {
    # Gets OS from version string
    $server_os = $_[0];
    $server_os =~ s/^.*(win|linux).*$/\1/;
    return $server_os;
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
		    my @temp_query=map { h($_) } split (/\n/,`$QstatPath -timeout 60 -htmlmode -carets -nh -cn -tsw -u -R -P -q4s @{[qsafe($_)]} -raw ,,`);
		    foreach (@temp_query) {
			push(@query_results, h($_));
		    }
		    # Add empty element to emulate -q4m query
		    push(@query_results, "");
		}
	    } else {
		@query_results = map { h($_) } split (/\n/,`$QstatPath -timeout 60 -htmlmode -carets -nh -cn -tsw -u -R -P -q4m @{[qsafe($q_master)]} -raw ,,`);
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
	    @temp_list = map { h($_) } split (/\n/,`$QstatPath -timeout 60 -htmlmode -carets -nh -cn -tsw -u -R -P -q4m @{[qsafe($q_master_search)]} -raw ,,`);
	}

	our $serverline = 1;
        our $rulesline = 0;
        our $playerline = 0;

	foreach my $temp_query_element (@temp_list) {
            chomp;
            @_ = split(/,,/,$temp_query_element);
	    
	    if ($_[0] eq "Q4M") {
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
	    
	    if ($serverline && $_[0] eq "Q4S") {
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
                #
                # NOTE TO SELF:
                # This will not always give an accurate head count.  Since the birth of Q4TV
                # you will get duplicate player counts due to the fact that both the standalone
                # and its q4tv server will display the same players.
                # No one would ever notice but you should get off your lazy ass to fix this issue
                # someday!
                $total_scanned_players++;
		
		# Make a list for all the players in case it needs to be added to main array
		push(@temp_query_players,$temp_query_element);
		if ($q_search_type eq "player") {
		    $playername_stripped = &stripcolors("$_[0]");
		    if ($playername_stripped && $playername_stripped =~ /^$q_search_string_search$/i) {
			$search_match=1;
			next;
		    }
		} elsif ($q_search_type eq "clan") {
		    $clanname_stripped = &stripcolors("$_[3]");
		    if($q_search_string && $clanname_stripped =~ /^$q_search_string_search$/i) {
			$search_match=1;
			next;
		    }
		}

		# Make a list for all the players in case it needs to be added to main array
		if ($q_search_type eq "player") {
		    our $serverline = 0;
		    our $rulesline = 0;
		    our $playerline = 1;
		    $playername_stripped = &stripcolors("$_[0]");
		    if ($playername_stripped && $playername_stripped =~ /^$q_search_string_search$/i) {
			$search_match=1;
			next;
		    }
		} elsif ($q_search_type eq "clan") {
		    our $serverline = 0;
		    our $rulesline = 0;
		    our $playerline = 1;
		    $clanname_stripped = &stripcolors("$_[3]");
		    if($q_search_string && $clanname_stripped =~ /^$q_search_string_search$/i) {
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
	<input name="q_protocol" type="hidden" value="$q_protocol" />
	<input name="q_gametype" type="hidden" value="$q_gametype" />
	<input name="q_map" type="hidden" value="$q_map" />
	<input name="q_master" type="hidden" value="$q_master" />
	<input name="q_showempty" type="hidden" value="$q_showempty" />
	<input name="q_showfull" type="hidden" value="$q_showfull" />
        <input name="q_showtv" type="hidden" value="$q_showtv" />
	<input name="q_showlocked" type="hidden" value="$q_showlocked" />
	<input name="q_pureonly" type="hidden" value="$q_pureonly" />
	<input name="q_pbonly" type="hidden" value="$q_pbonly" />
	<input name="q_favsonly" type="hidden" value="$q_favsonly" />
	<input name="q_mod" type="hidden" value="$q_mod" />
	<input name="q_country" type="hidden" value="$q_country" />
	!;
    if ($_[0] eq "search") {
	print qq!<input name="q_sort" type="hidden" value="" />!;
    } elsif ($_[0] eq "showfindplayerclan") {
	print qq!<input name="q_sort" type="hidden" value="$q_sort" />!;
    }
}

sub printSearchBoxForm {
# Print the Search Player/Clan form
print qq!<form method="get" action="q4mon-browser.pl" name="query3">
          <table width="387" border="0" cellspacing="0" cellpadding="0" class="search">
      <tr>
        <td><table width="100%" border="0" cellpadding="0" cellspacing="0">
          <tr>
          <td width="18" height="14" style="background-image:url($ImageURL/bg/find_tl.gif)">&nbsp;</td>
            <td width="265" style="padding-left:5px;font-weight:bold;font-size:110%;">FIND PLAYER/CLAN</td>
            <td width="13" height="14" style="background-image:url($ImageURL/bg/find_tr.gif)">&nbsp;</td>
            <td bgcolor="#131707">&nbsp;</td>
          </tr>
        </table>
          <table width="100%" border="0" cellpadding="0" cellspacing="0" id="optionbutrow">
            <tr>
              <td style="padding-left:20px">SEARCH FOR: </td>
              <td><input name="q_search_type" type="radio" value="player" checked />
                PLAYER</td>
              <td><input name="q_search_type" type="radio" value="clan" />
                CLAN</td>
            </tr>
          </table>
          <table width="100%" border="0" cellpadding="0" cellspacing="0" id="textboxrow">
            <tr>
              <td onclick="document.query3.textbox.focus()"><input name="q_search_string" type="text" id="textbox" size="25" /></td>
            </tr>
          </table>
          <table width="100%" border="0" cellpadding="0" cellspacing="0" id="buttonrow" style="height:57px">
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
                <td><input type="image" value="SEARCH" src="$ImageURL/buttons/search_button.gif" id="searchbutton" onMouseOver="MM_swapImage('searchbutton','','$ImageURL/buttons/search_button_mover.gif',1)" onMouseOut="MM_swapImgRestore()" /></td><td align="center">
<select name="q_master_search" class="formobj" tabindex="11">\n!;
# Write Master Listbox for FIND PLAYER/CLAN
if ($browser_cache && -e $browser_cache) {
    @temp_list=('Local Cache','q4master.idsoftware.com');
} else {
    @temp_list=('q4master.idsoftware.com');
}

foreach (@temp_list) {
    my $selected = "";
    if ($_ eq "$q_master_search") {
	$selected = "selected";
    }
    print "<option value=\"$_\" $selected>$_</option>";
    $selected="";
}
print qq!</select><input name="browser_func" type="hidden" value="SEARCH" />
    </td>
    </tr>
    </table></td>
    </tr>
    </table>
    <div align="right">EXACT matches only<br /><i>wildcards (*) may be used</i></div>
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
	if ($server_mod_final =~ /.*$_.*/i) {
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

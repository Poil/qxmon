#-------------------------------------------------------------#
# Q4mon - QUAKE 4 BROWSER / MONITOR
#
# http://www.dev1ance.net
#
# q4mon was derived from the late q3mon.pl and Qsmon.  It uses
# qstat to query quake servers and then formats the results for
# your web server.  I never intended for q4mon to be made public
# because my html and perl skills are somewhat questionable, so you may
# have to poke around a little until it's configured to your liking.
#
# ------------------------------------------------------------#
our $version = '2.4a';               # Don't change this #
# ------------------------------------------------------------#

######################################################################
# GLOBAL OPTIONS
######################################################################
# Cookie restrictions (optional)
# Fill in your site's domain and path if you want to restrict them.
our $cookie_domain = "";
our $cookie_path = "";

# Enable/disable Geo::IP Perl module (see README file)
# Web: http://www.maxmind.com/app/perl
# NOTE: If $use_geoip is enabled and this module is not properly installed, you WILL encounter a web server error
our $use_geoip = "0"; # Disable: 0 Enable: 1

# Optional GeoIP modules: City, Region and ISP
# If you do not have the following .dat files you may leave them as is below.
# If you do, but simply want to disable this feature (for faster browser listings), leave these blank.
#our $geoip_city_dat = "/usr/share/GeoIP/GeoLiteCity.dat";
our $geoip_city_dat = "";
our $geoip_isp_dat = "";
#our $geoip_isp_dat = "/usr/share/GeoIP/GeoIPISP.dat";

# Enable/disable Time::HiRes Perl module (see README file)
# Web: http://search.cpan.org/~jhi/Time-HiRes-1.83/HiRes.pm
our $use_hires = "1"; # Disable: 0 Enable: 1

# Path to your q4mon css file
# 2 stylesheet/skins have been included with this release:
# q4mon-default.css (works with both q4mon-browser and q4mon-spy)
# q4mon-grey.css (works only with q4mon-spy)
our $stylesheet = "/q4mon/css/q4mon-default.css";

# Path to your qstat binary/executable
# NOTE: This must be an absolute path in order for local caching to work.
# Relative paths won't work anymore. ./qstat or ../somedir/qstat/qstat.exe <= BAD

#our $QstatPath = "c:\qstat\qstat.exe"; # Windows
our $QstatPath = "/usr/local/bin/qstat"; # Linux

# Path to your images_q4mon directory. Relative or absolute paths will work.
our $ImageURL = "/q4mon/images_q4mon";

# Color of the '<currentplayers> / <maxplayers>' text if the server is full.
# Also used for ping text if > 300.
our $server_full_color = '#a32803';


# Mod URL linking
# format: 'fs_game'=>'url for the fs_game',
# case insensitive
our %mod_url=(
	      'bada'=>'http://www.badabum.net/',
	      'baseft_instagib'=>'http://www.baseft.com/',
	      'Delta CTF'=>'http://www.deltactf.com/',
	      'Expert'=>'http://expertctf.net/',
	      'GameType Revolution'=>'http://gtr.quakedev.com/',
	      'gank'=>'http://www.spectra-digital-media.com/EKM.htm',
	      'q4max'=>'http://www.q4max.com/',
	      'q4w'=>'http://www.q4w.org/',
	      'q4wfr'=>'http://www.wfrevolution.com/',
	      'q4x'=>'http://quake4x.com/',
	      'ra4'=>'http://rocketarena.planetquake.gamespy.com/',
	      'sabot'=>'http://www.oakbots.co.uk/forums/viewforum.php?f=7',
	      'weapons'=>'http://www.planetquake.com/wod/',
	      'x-battle'=>'http://www.xbattle.de/',
	      );

######################################################################
# Q4mon Server Spy config (q4mon-spy.pl)
######################################################################
# Enter one or more default quake 4 servers to monitor. Include
# each ip:port in single quotes and separate them by commas.
#
# ie: ('ip:port','ip:port','ip:port')
our @quake4servers = ('213.251.173.32:28005','213.251.173.32:28007','213.251.185.114:28005','213.251.185.114:28007');

# How many custom server listings shall we allow? (0 to disable function)
# ie: http://somehost/q4mon/q4mon-spy.pl?ip:port,ip:port,ip:port,ip:port,ip:port would be 5.
#
# Do not disable if you intend to spy on servers via q4mon-browser.pl. Set it to at least 1.
our $MaxGets = "10";

# Enable titles
# This will popup a small box containing the actual name and color formatting when
# you hold you mouse over a name or clan tag. Disable=0 Enable=1
our $nametitles = "1";

# Non-Team row
our $highlight_row='#7f4e00';

# Strogg Team background color
our $background_row_strogg='#452406'; # when mouse is off
# Strogg Team background color
our $highlight_row_strogg='#8b490d'; # when mouse is over

# Marine Team background color
our $background_row_marine='#1f2d10'; # when mouse is off
# Marine Team background color
our $highlight_row_marine='#3f5b21'; # when mouse is over

# Spec Team background color
our $background_row_spec='#232020'; # when mouse is off
# Spec Team background color
our $highlight_row_spec='#474141'; # when mouse is over

# Active background color
our $background_row_active='#282b15'; # when mouse is off
# Active background color
our $highlight_row_active='#646b34'; # when mouse is over

######################################################################
# Q4mon Browser config (q4mon-browser.pl)
######################################################################

# Cache file: (See 'Caching the Master Server' section in README file)
#
# If you decide that you want to schedule/cron update_cachefile.pl, this
# is the cache file which the script will create. Leave this blank to
# disable a local cache option in the drop down box.

#our $browser_cache = ''; #USE THIS TO DISABLE
our $browser_cache = '/var/www/html/q4mon/cache/cache_list';

# Custom message:
# This is not required.  Text will be appended to the 'A Few Notes'
# table on the main page. Leave this blank if you wish.

#our $browser_custom_message = ''; # USE THIS FOR NO MESSAGE
our $browser_custom_message = '

<div style="border-top:0px solid #484e27;border-bottom:1px solid #484e27;text-align:left;">Local Cache is scheduled to update every <b>5 minutes</b>.</div><br>
<div align="center"><b>Supported Game Launchers</b>:<br>
<a href="http://www.qtracker.com/" target="_blank">Qtracker</a><br>
<a href="http://www.hlsw.net/" target="_blank">HLSW</a><br>
<a href="http://www.kquery.com" target="_blank">KQUERY</a><br>
<a href="http://www.xfire.com" target="_blank">XFIRE</a></div>
<b>Ping Results</b>:<br><span class="greytext">Ping times listed here are server side.  This means that they are not the ping times from your computer to the q4 servers, rather the ping times from this web server to the q4 servers.</span><br><br>

';

# General table underlying border colors (common)
our $browser_tbl_brd = '#7f4e00'; 
# Default color of the result table rows
our $browser_def_rowcolor = '#0F1009';
# Color of the server table row (mouse over) highlights
our $browser_mo_highlight = '#2e2f1f';
# Color of a selected server's row
our $browser_onclick_selected = '#7f4e00';
# Text color of the mods which display under the MOD column.
our $browser_modcolor = '#f8c806';
# Text color of the column title of which the servers are sorted
our $sorted_txtcolor = '#df8800';

# Background color of the column in which the servers are sorted
# *** This will not display properly in IE so I've disabled it for now.
#our $sorted_bgcolor = '#1c1e0e';
######################################################################

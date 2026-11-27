#-------------------------------------------------------------#
# Q3mon - QUAKE 3 BROWSER / MONITOR
#
# http://www.dev1ance.net
#
# q3mon was derived from the late q3mon.pl and Qsmon.  It uses
# qstat to query quake servers and then formats the results for
# your web server.  I never intended for q3mon to be made public
# because my html and perl skills are somewhat questionable, so you may
# have to poke around a little until it's configured to your liking.
#
# ------------------------------------------------------------#
our $qx_version = '0.2a';               # Don't change this #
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
# Leave them blank if you simply want to disable this feature (faster browser listings)
our $geoip_city_dat = "/usr/share/GeoIP/GeoLiteCity.dat";
our $geoip_isp_dat = "/usr//share/GeoIP/GeoIPISP.dat";

# Enable/disable Time::HiRes Perl module (see README file)
# Web: http://search.cpan.org/~jhi/Time-HiRes-1.83/HiRes.pm
our $use_hires = "1"; # Disable: 0 Enable: 1

# Path to your q3mon css file
# 2 stylesheet/skins have been included with this release:
# q3mon-default.css (works with both q3mon-browser and q3mon-spy)
# q3mon-grey.css (works only with q3mon-spy)
our $stylesheet = "/q3mon/css/q3mon-default.css";

# Path to your qstat binary/executable
# NOTE: This must be an absolute path in order for local caching to work.
# Relative paths won't work anymore. ./qstat or ../somedir/qstat/qstat.exe <= BAD

#our $QstatPath = "c:\qstat\qstat.exe"; # Windows
our $QstatPath = "/usr/local/bin/qstat"; # Linux

# Path to your images_q3mon directory. Relative or absolute paths will work.
our $ImageURL = "/q3mon/images_q3mon";

# Color of the '<currentplayers> / <maxplayers>' text if the server is full.
# Also used for ping text if > 300.
our $server_full_color = '#a32803';


# Mod URL linking
# format: 'fs_game'=>'url for the fs_game',
# case insensitive
our %mod_url=(
	      'arena'=>'http://www.planetquake.com/servers/arena/',
	      'beryllium'=>'http://www.planetquake.com/beryllium/',
	      'cpma'=>'http://www.promode.org/',
	      'damned'=>'http://www.q3nemesis.com/',
	      'defrag'=>'http://www.planetquake.com/defrag/',
	      'excessive'=>'http://www.planetquake.com/excessive/',
	      'excessiveplus'=>'http://www.excessiveplus.net/',
	      'NoGhost'=>'http://www.noghost.net/',
	      'osp'=>'http://www.orangesmoothie.com/',
	      'Q3UT3'=>'http://www.urbanterror.net/',
	      'threewave'=>'http://www.threewave.com/',
	      'ufreeze'=>'http://www.ufreeze.com/',
	      );

######################################################################
# Q3mon Server Spy config (q3mon-spy.pl)
######################################################################
# Enter one or more default quake 3 servers to monitor. Include
# each ip:port in single quotes and separate them by commas.
#
# ie: ('ip:port','ip:port','ip:port')
our @quake3servers = ('213.251.173.32:27960','213.251.173.32:27962','213.251.173.32:27966','213.251.173.32:27968','213.251.185.114:27960','213.251.185.114:27962','213.251.185.114:27964');

# If you have stats url for your server, match them up below.
# The first 'key' must be the server's IP:PORT with all .'s and :'s removed
our %server_stats=(
                   );
our %player_loads=(
                   '2132511733227960'=>'http://ns21082.ovh.net/mrtg/',
		   '2132511733227962'=>'http://ns21082.ovh.net/mrtg/',
                   '2132511733227966'=>'http://ns21082.ovh.net/mrtg/',
                   '2132511733227968'=>'http://ns21082.ovh.net/mrtg/',
                   '21325118511427960'=>'http://ns21092.ovh.net/mrtg/',
                   '21325118511427962'=>'http://ns21092.ovh.net/mrtg/',
                   '21325118511427964'=>'http://ns21092.ovh.net/mrtg/',
                   );

# How many custom server listings shall we allow? (0 to disable function)
# ie: http://somehost/q3mon/q3mon-spy.pl?ip:port,ip:port,ip:port,ip:port,ip:port would be 5.
#
# Do not disable if you intend to spy on servers via q3mon-browser.pl. Set it to at least 1.
our $MaxGets = "10";

# Enable titles
# This will popup a small box containing the actual name and color formatting when
# you hold you mouse over a name or clan tag. Disable=0 Enable=1
our $nametitles = "1";

# This causes the player table row to highlight with a specified color when your mouse moves over it.
# Non-Team or Spectator row
our $highlight_row='#a9a9a9';

# Red Team background color
our $background_row_red='#360100'; # when mouse is off
# Red Team background color
our $highlight_row_red='#9b0202'; # when mouse is over

# Red Team background color
our $background_row_blue='#0d0129'; # when mouse is off
# Red Team background color
our $highlight_row_blue='#010191'; # when mouse is over

######################################################################
# Q3mon Browser config (q3mon-browser.pl)
######################################################################

# Cache file: (See 'Caching the Master Server' section in README file)
#
# If you decide that you want to schedule/cron update_cachefile.pl, this
# is the cache file which the script will create. Leave this blank to
# disable a local cache option in the drop down box.

#our $browser_cache = ''; #USE THIS TO DISABLE
our $browser_cache = '/var/www/html/q3mon/cache/cache_list';

# Custom message:
# This is not required.  Text will be appended to the 'A Few Notes'
# table on the main page. Leave this blank if you wish.

#our $browser_custom_message = ''; # USE THIS FOR NO MESSAGE
our $browser_custom_message = '<div style="border-bottom:1px solid #7b0901;text-align:left;">Local Cache is scheduled to update every <b>10 minutes</b>.</div><br><div align="center"><b>Supported Game Launchers</b>:<br><a href="http://www.qtracker.com/" target="_blank">Qtracker</a><br><a href="http://www.hlsw.net/" target="_blank">HLSW</a><br><a href="http://www.kquery.com" target="_blank">KQUERY</a><br><a href="http://www.xfire.com" target="_blank">XFIRE</a></div><b>Ping Results</b>:<br><span class="greytext">Ping times listed here are server side.  This means that they are not the ping times from your computer to the q3 servers, rather the ping times from this web server to the q3 servers.</span><br><br>';

# General table underlying border colors (common)
our $browser_tbl_brd = '#610000'; 
# Default color of the result table rows
our $browser_def_rowcolor = '#0F1009';
# Color of the server table row (mouse over) highlights
our $browser_mo_highlight = '#590600';
# Color of a selected server's row
our $browser_onclick_selected = '#8f3d00';
# Text color of the mods which display under the MOD column.
our $browser_modcolor = '#ff6d00';
# Text color of the column title of which the servers are sorted
our $sorted_txtcolor = '#ffff00';

# Backgroun color of the column of which the servers are sorted
# *** This will not display properly in IE so I've disabled it for now.
#our $sorted_bgcolor = '#1c1e0e';
######################################################################

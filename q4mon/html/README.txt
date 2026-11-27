Q4mon - QUAKE 4 BROWSER / MONITOR
The $0.10 guide. 


--------------------------------------------------------------------------------

Q4mon was originally derived from the late q3mon.pl and Qsmon. It began as a simple q4 monitor but has since developed into a powerful game browser and search engine. It uses qstat to query quake servers and then formats the results for your web server. I never intended for Q4mon to be made public because my html and perl skills are somewhat questionable, so you may have to poke around a little until it's configured to your liking.

Q4mon now has a home and is available for anyone who wants to use it: http://www.qxmon.net/ 

Enjoy!
slackX (http://www.dev1ance.net)


--------------------------------------------------------------------------------

 
REQUIREMENTS:
- A web server which allows .cgi/.pl execution
- qstat v2.09 or 2.10 (for qxmon versions 2.3a or OLDER)
- qstat v2.11 (for qxmon versions 2.3a or LATER)

http://www.qstat.org/ or CVS at http://sourceforge.net/projects/qstat/

NOTE: The Quake 4 / Doom 3 Engine will not allow player scores to be queried. This is not a bug in Q4mon or qstat.


INSTALLATION:
- Extract q4mon-xxx.tar.gz
- cd into to the extracted html directory. Move the entire q4mon directory somewhere accessible to your web server and its visitors.
- Allow cgi or pl execution for this directory in your web server's config. Apache users: You may use an 'Options ExecCGI' or alternatively 'AddHandler cgi-script .pl' (not as secure).
- Change q4mon-browser.pl and q4mon-spy.pl's permissions so that it may be executed by the web server. Apply changes for the images_q4mon, css, q4mon_includes files/directories as well so that they are readable.

(Optional)
Time::HiRes
- For 'server listing time' to be displayed in microseconds, you'll need to install the Time::HiRes perl module and enable $use_hires in config.pl. Time::HiRes can be downloaded from cpan: http://search.cpan.org/~jhi/Time-HiRes-1.82/HiRes.pm
Geo::IP
- Searching / sorting by country, or displaying a server's country flag requires that you have the Geo::IP Perl module installed. If you want to enable this feature in q4mon then you must enable $use_geoip in config.pl.

CONFIGURATION:
config.pl:

- Follow the instructions documented inside the script.

q4mon-browser.pl:

- Edit the shebang (#!/usr/bin/perl) so that it points to your perl executable (if necessary). 

q4mon-spy.pl:

- Edit the shebang (#!/usr/bin/perl) so that it points to your perl executable (if necessary)

update_cachefile.pl:

- See 'Caching the Master Server' below


--------------------------------------------------------------------------------

Caching the Master Server
Caching the master server is a very good idea and should certainly be enabled if you have access to crontab or some sort of task scheduler on your web server. Basically what this will do is store all known q4 servers and their info (from q4master.idsoftware.com) to a file on your host's hard drive. So instead of waiting 30+ seconds to query the q4master every time you push the 'get new list' button, q4mon will already have all the info available and can process the results immediately. The only downside is that the server lists will not be real-time, they can only be as new as the time it takes between updating the cache file. Which leads us to...

Enabling Local Cache:
- cd into the local_cache directory which was originally extracted. Move the included q4mon directory somewhere on your hard drive. ie: /usr/local/q4mon or c:\q4mon.
- Edit update_cachefile.pl found in the q4mon/bin directory and change the first 'require' line to point to your config.pl. This must be an absolute path.
- Now edit the $browser_cache value found in the config.pl which you probably have moved to your web earlier. This will be the filename (not directory) that update_cachefile.pl will create, and the file which q4mon-browser.pl will read.
- Set your task scheduler to execute update_cachefile.pl. I personally update it every 5 minutes.

Linux users should edit the perl header (#!/usr/bin/bash) appropriately, especially if you don't execute the script with 'perl /somepath/update_cachefile.pl'

Crontab example (5 minute updates):
*/5 * * * * /usr/bin/perl /usr/local/q4mon/bin/update_cachefile.pl > /dev/null 2>&1

Disabling Local Cache:
- Edit config.pl and set the $browser_cache value to ' '. Ex: our $browser_cache = ' ';
- Delete update_cachefile.pl and the cache folder.


--------------------------------------------------------------------------------


USAGE:
Q4mon is actually 2 tools in 1. Simply delete q4mon-browser.pl if you don't need the server browser. When q4mon-browser.pl is missing, q4mon-spy will no longer display the "- go to server browser -" link. q4mon-spy works just fine independently.

- Pointing your browser to http://yoursite/yourq4monPath/q4mon-spy.pl will monitor each server listed in $quake4servers.
- Pointing your browser to http://yoursite/yourq4monPath/q4mon-browser.pl will bring you to the server browser page.
- If $MaxGets is enabled you may also use q4mon-spy to display custom servers. Separate each by commas.

Examples:
http://yoursite/yourq4monPath/q4mon-spy.pl?70.85.224.178:28004
http://yoursite/yourq4monPath/q4mon-spy.pl?70.85.224.178:28004,70.86.90.109:28004

Map Images:
Level shots can easily be added. Simply save a custom map's levelshot as a jpeg (.jpg not .jpeg) in your images_q4mon/mp/ directory. The filename must match that of the map name. You may want to do this as new maps are released. 


--------------------------------------------------------------------------------

That should be about it. Feel free to poke around with the code, never stopped me :P All I ask is that you do not remove or edit the footer credits. 

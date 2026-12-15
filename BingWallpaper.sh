#!/bin/sh
localDir="/Users/$USER/Pictures/BingWallpaper"
#filenameRegex=".*"$(date "+%Y-%m-%d")".*jpg"
log="$localDir/log.log"
# today: 0, yesterday: 1, tomorrow: -1
daysBefore=0
if [[ ! -z $1 ]]; then
  daysBefore=$1
fi
filenameRegex=".*"$(date -v"-${daysBefore}d" "+%Y-%m-%d")".*jpg"
bingDailyUrl="http://www.bing.com/HPImageArchive.aspx?format=xml&idx=$daysBefore&n=1&mkt=zh-CN"

findResult=$(find $localDir -regex $filenameRegex)
if [ ! -n "$findResult" ]; then
    baseUrl="cn.bing.com"
    imgurl=$(expr "$(curl -L $bingDailyUrl)" : ".*<url>\(.*\)</url>")
    imgurl=${imgurl/1920x1080/UHD}
    filename=$(expr "$imgurl" : ".*id=OHR.\(.*\)&amp;rf")
    echo $(date -v"-${daysBefore}d" "+%Y-%m-%d")-$filename
    localpath="$localDir/$(date -v"-${daysBefore}d" "+%Y-%m-%d")-$filename"
    curl -o $localpath $baseUrl$imgurl
    osascript -e "                              \
        tell application \"System Events\" to   \
            tell desktop 1 to                   \
                set picture to \"$localpath\""
    osascript -e "display notification \"$filename Downloaded\" with title \"BingWallpaper\""
    copyright=$(expr "$(curl -L $bingDailyUrl)" : ".*<copyright>\(.*\)</copyright>")
    echo "$(date +"%Y-%m-%d %H:%M:%S") Downloaded $(date -v"-${daysBefore}d" "+%Y-%m-%d")-$filename" >> $log
    echo "$copyright" >> $log
else
    echo "$(date +"%Y-%m-%d %H:%M:%S") Exist" >> $log
    exit 0
fi

#!/system/bin/sh

# Module directory (where the script is located)
MODPATH=${0%/*}

# Logging configuration
LOGFILE="$MODPATH/service.log"    # Log file
MAX_LOG_SIZE=$((5 * 1024 * 1024)) # 5 MB
MAX_LOG_FILES=3                   # Keep up to 3 archived logs
MAX_LOG_AGE_DAYS=7                # Delete logs older than 7 days

# Bangla Fonts
BENGALI_FONTS=(
	"$MODPATH/system/fonts/NotoSansBengaliUI-VF.ttf"
	"$MODPATH/system/fonts/NotoSansBengali-VF.ttf"
	"$MODPATH/system/fonts/NotoSerifBengali-VF.ttf"
)

# Paths for cleanup
DATA_FONTS_DIR="/data/fonts"

# Ensure the log directory exists
mkdir -p "$MODPATH"

# Logging function with user feedback
log() {
	# Delete old log files
	find "$MODPATH" -name "$(basename "$LOGFILE")*" -type f -mtime +$MAX_LOG_AGE_DAYS -exec rm -f {} \;

	# Check if log file exists and is too large
	if [ -f "$LOGFILE" ] && [ $(stat -c%s "$LOGFILE") -gt $MAX_LOG_SIZE ]; then
		# Rotate logs
		for i in $(seq $MAX_LOG_FILES -1 1); do
			if [ -f "$LOGFILE.$i" ]; then
				mv "$LOGFILE.$i" "$LOGFILE.$((i + 1))"
			fi
		done
		mv "$LOGFILE" "$LOGFILE.1"
	fi

	# Create log message
	local log_message="$(date '+%Y-%m-%d %H:%M:%S') - $1"
	echo "$log_message" >>"$LOGFILE"

	# Display simplified message to user
	echo "[*] $(echo "$1" | sed 's/^[A-Z]*: //')"
}

# Function to check if a package/service exists
service_exists() {
	pm list packages | grep -q "$1"
	return $?
}

# Log script header
log "================================================"
log "Custom Bangla Font service.sh Script"
log "Brand: $(getprop ro.product.brand)"
log "Device: $(getprop ro.product.model)"
log "Android Version: $(getprop ro.build.version.release)"
log "================================================"

# Wait until the device has completed booting
while [ "$(getprop sys.boot_completed)" != "1" ]; do
	sleep 5
done

# Wait until the /sdcard directory is available
while [ ! -d /sdcard ]; do
	sleep 5
done

log "INFO: Service started."

# Function to replace Bengali fonts
replace_bangla_fonts() {
	log "INFO: Starting emoji replacement process..."

	# Check if source Bengali fonts exist
	for FONT in "${BENGALI_FONTS[@]}"; do
		if [ ! -f "$FONT" ]; then
			log "ERROR: Source Bengali font not found: $(basename "$FONT"). Skipping replacement."
			return
		fi
	done

	# Replace Bengali fonts
	for FONT in "${BENGALI_FONTS[@]}"; do
		TARGET="/system/fonts/$(basename "$FONT")"

		if [ -f "$FONT" ]; then
			log "INFO: Replacing $TARGET with $FONT"
			if cp -f "$FONT" "$TARGET"; then
				chmod 644 "$TARGET"
				log "INFO: Successfully replaced $TARGET"
			else
				log "ERROR: Failed to replace $TARGET"
			fi
		else
			log "ERROR: Source Bengali font not found: $FONT"
		fi
	done

	log "INFO: Bangla Font replacement process completed."
}

replace_bangla_fonts

log "INFO: Service completed."
log "================================================"

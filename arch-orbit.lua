local colored = "\27[34m"
local green = "\27[32m"
local reset = "\27[0m"

local function playBanner()
print(colored .. [[             _     _

| |   (_)  _
___   ____| |__  _ _| |_
/ _ \ / ___)  _ \| (_   _)

| |_| | |   | |_) ) | | |_
\___/|_|   |____/|_|  \__)
]] .. reset)
end

local function pickFolder(description)
description = description or "Select a folder"
-- Intenta usar zenity (GTK/GNOME) o kdialog (KDE/Plasma)
local cmd = string.format(
	[[zenity --file-selection --directory --title="%s" 2>/dev/null || kdialog --getexistingdirectory "$HOME" --title "%s" 2>/dev/null]],
	description,
	description
)

local handle = io.popen(cmd)
if not handle then return nil end

	local selected_path = handle:read("*l")
	handle:close()

	return (selected_path and selected_path ~= "") and selected_path or nil
	end

	local CATEGORIES = {
		-- Videos
		mp4 = "Videos", mkv = "Videos", avi = "Videos", mov = "Videos",
		wmv = "Videos", flv = "Videos", webm = "Videos",
		-- Audios
		mp3 = "Audios", wav = "Audios", flac = "Audios", aac = "Audios",
		ogg = "Audios", m4a = "Audios", wma = "Audios",
		-- Programs / Scripts
		sh = "Programs", bin = "Programs", appimage = "Programs",
		lua = "Programs", py = "Programs", exe = "Programs",
		-- Installers / Packages
		pkg = "Installers", zst = "Installers", deb = "Installers",
		rpm = "Installers", flatpak = "Installers", iso = "Installers",
		-- Images
		jpg = "Images", jpeg = "Images", png = "Images", gif = "Images",
		bmp = "Images", webp = "Images", svg = "Images", ico = "Images"
	}

	local function getCategory(filename)
	local ext = filename:match("%.([^%.]+)$")
	if ext then
		return CATEGORIES[ext:lower()] or "Others"
		end
		return "Others"
		end

		local function Organize(folder)
		folder = folder:gsub("/$", "")

		-- Lista solo archivos (-type f) en el nivel actual (-maxdepth 1)
		local p = io.popen('find "' .. folder .. '" -maxdepth 1 -type f -printf "%f\\n"')
		if not p then
			print("Error scanning folder.")
			return
			end

			local created_folders = {}
			local moved_count = 0

			for filename in p:lines() do
				local category = getCategory(filename)
				local target_dir = folder .. "/" .. category

				if not created_folders[category] then
					os.execute('mkdir -p "' .. target_dir .. '"')
					created_folders[category] = true
					end

					local old_path = folder .. "/" .. filename
					local new_path = target_dir .. "/" .. filename

					local ok, err = os.rename(old_path, new_path)
					if ok then
						print(green .. "[MOVED] " .. reset .. filename .. " -> " .. colored .. category .. "/" .. reset)
						moved_count = moved_count + 1
						else
							print("[SKIPPED] " .. filename .. " (" .. tostring(err) .. ")")
							end
							end

							p:close()
							print("\nDone! Organized " .. colored .. moved_count .. reset .. " file(s).")
							end

							local function Init()
							print("Select a path folder...")
							local folder = pickFolder("Choose the folder you want to organize")

							if folder then
								print("Selected folder: " .. colored .. folder .. reset .. "\n")
								Organize(folder)
								else
									print("No folder selected (or zenity/kdialog is not installed).")
									end
									end

									playBanner()
									Init()

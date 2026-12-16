local colored = "\27[34m"
local green = "\27[32m"
local yellow = "\27[33m"
local red = "\27[31m"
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
local ps_cmd = string.format(
	[[powershell -NoProfile -Sta -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = '%s'; if ($f.ShowDialog() -eq 'OK') { $f.SelectedPath }"]],
							 description
)

local handle = io.popen(ps_cmd)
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
		-- Programs
		exe = "Programs", bat = "Programs", cmd = "Programs",
		ps1 = "Programs", lua = "Programs", py = "Programs",
		-- Installers
		msi = "Installers", msix = "Installers",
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
		folder = folder:gsub("\\$", "")
		print(colored .. "[INFO] " .. reset .. "Scanning files in folder...")

		local p = io.popen('dir "' .. folder .. '" /b /a-d 2>nul')
		if not p then
			print(red .. "[ERROR] " .. reset .. "Could not scan the selected folder.")
			return
			end

			local created_folders = {}
			local moved_count = 0
			local skipped_count = 0

			for filename in p:lines() do
				local category = getCategory(filename)
				local target_dir = folder .. "\\" .. category

				if not created_folders[category] then
					os.execute('mkdir "' .. target_dir .. '" 2>nul')
					print(colored .. "[FOLDER] " .. reset .. "Ready: " .. colored .. category .. "\\" .. reset)
					created_folders[category] = true
					end

					local old_path = folder .. "\\" .. filename
					local new_path = target_dir .. "\\" .. filename

					local ok, err = os.rename(old_path, new_path)
					if ok then
						print(green .. "[MOVED] " .. reset .. filename .. " -> " .. colored .. category .. "\\" .. reset)
						moved_count = moved_count + 1
						else
							print(yellow .. "[SKIPPED] " .. reset .. filename .. " (" .. tostring(err) .. ")")
							skipped_count = skipped_count + 1
							end
							end

							p:close()

							print("\n----------------------------------------")
							if moved_count == 0 and skipped_count == 0 then
								print(yellow .. "[INFO] " .. reset .. "No files found to organize in this folder.")
								else
									print(green .. "[DONE] " .. reset .. "Organized " .. colored .. moved_count .. reset .. " file(s).")
									if skipped_count > 0 then
										print(yellow .. "[WARN] " .. reset .. "Skipped " .. yellow .. skipped_count .. reset .. " file(s).")
										end
										end
										print("----------------------------------------")
										end

										local function Init()
										print(colored .. "[INFO] " .. reset .. "Opening folder selection window...")
										local folder = pickFolder("Choose the folder you want to organize")

										if folder then
											print(colored .. "[SELECTED] " .. reset .. folder .. "\n")
											Organize(folder)
											else
												print(yellow .. "[CANCELLED] " .. reset .. "No folder was selected.")
												end
												end

												playBanner()
												Init()

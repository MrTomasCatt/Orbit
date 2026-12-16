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

	local p = io.popen('dir "' .. folder .. '" /b /a-d')
	if not p then
		print("Error scanning folder.")
		return
	end

	local created_folders = {}
	local moved_count = 0

	for filename in p:lines() do
		local category = getCategory(filename)
		local target_dir = folder .. "\\" .. category

		if not created_folders[category] then
			os.execute('mkdir "' .. target_dir .. '" 2>nul')
			created_folders[category] = true
		end

		local old_path = folder .. "\\" .. filename
		local new_path = target_dir .. "\\" .. filename

		local ok, err = os.rename(old_path, new_path)
		if ok then
			print(green .. "[MOVED] " .. reset .. filename .. " -> " .. colored .. category .. "\\" .. reset)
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
		print("No folder selected.")
	end
end

playBanner()
Init()

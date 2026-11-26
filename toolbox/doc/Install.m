%[text] # Install Terminal in MATLAB
%[text] This script downloads and installs the latest release of Terminal from GitHub.
%[text] ## What to expect:
%[text] - If Terminal is already installed, the current version is shown and you are asked whether to continue. Press Enter to proceed or type "n" to cancel.
%[text] - The script downloads Terminal.mltbx from the latest GitHub release.
%[text] - In R2026b and later, the toolbox is installed with mpminstall, which replaces any existing Terminal installation.
%[text] - In earlier releases, any existing Terminal installation is uninstalled first and the toolbox is installed with matlab.addons.install.
%[text] - The temporary .mltbx file is deleted after installation.
%[text] - A Terminal window opens so you can start using it right away. \
%[text] ## Requirements:
%[text] - Internet access (to reach github.com)
%[text] - MATLAB R2024b or later \
%%
%[text] ## Check for an existing installation
% Match on the toolbox ID: the display name differs between installs from
% the .mltbx ("Terminal") and from File Exchange ("terminal-in-matlab").
terminalID = "9e8f4a2b-3c1d-4e5f-a6b7-8c9d0e1f2a3b";
useMPM = ~isMATLABReleaseOlderThan("R2026b");  % mpminstall accepts .mltbx from R2026b
addons = matlab.addons.installedAddons;
terminalAddon = addons(addons.Identifier == terminalID, :);
if ~isempty(terminalAddon)
    disp("Terminal " + terminalAddon.Version + " is already installed.");
    reply = input("Re-install with the latest version? [Y/n]: ", "s");
    if strtrim(lower(reply)) == "n"
        disp("Installation cancelled.");
        return
    end
    if ~useMPM
        disp("Uninstalling Terminal " + terminalAddon.Version + "...");
        matlab.addons.uninstall(terminalID);
    end
end
%%
%[text] ## Download the latest release
url = "https://github.com/matlab/terminal-in-matlab/releases/latest/download/Terminal.mltbx";
mltbxFile = fullfile(tempdir, "Terminal.mltbx");

disp("Downloading Terminal.mltbx from GitHub...");
websave(mltbxFile, url);

disp("Download complete.");

disp("Installing terminal...");
if useMPM
    mpminstall(mltbxFile, AllowVersionReplacement=true, Prompt=false);
else
    matlab.addons.install(mltbxFile);
end
delete(mltbxFile);
disp("Terminal " + terminal.version() + " installed successfully.");
%%
%[text] ## Open a Terminal
edit(fullfile(fileparts(which("terminal.m")), "doc","GettingStarted.mlx"))
cd(userpath)
terminal();

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline","rightPanelPercent":42.5}
%---

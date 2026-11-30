% Copyright 2026 The MathWorks, Inc.

function package(toolboxVersion)
%PACKAGE Build the Terminal.mltbx toolbox package.
%
%   package()          — build using the version in terminalVersion.m
%   package("1.2.0")   — build with an explicit version string
%
% Examples:
%   >> run('build/package.m')                  % local dev build
%   >> package("1.2.0")                        % CI release build

    arguments
        toolboxVersion (1,1) string = ""
    end

    projectDir = fileparts(fileparts(mfilename('fullpath')));
    toolboxDir = fullfile(projectDir, 'toolbox');
    distDir = fullfile(projectDir, 'dist');
    if ~isfolder(distDir)
        mkdir(distDir);
    end
    outputFile = fullfile(distDir, 'Terminal.mltbx');

    % --- Step 1: Resolve version ---
    if toolboxVersion == ""
        addpath(toolboxDir);
        toolboxVersion = terminalVersion();
    end
    if startsWith(toolboxVersion, 'v')
        toolboxVersion = extractAfter(toolboxVersion, 1);
    end
    fprintf('Version: %s\n', toolboxVersion);

    % Stamp terminalVersion.m with the full version (including suffix).
    versionFile = fullfile(toolboxDir, 'terminalVersion.m');
    fid = fopen(versionFile, 'w');
    fprintf(fid, 'function v = terminalVersion()\n');
    fprintf(fid, '%%TERMINALVERSION Return the installed toolbox version.\n');
    fprintf(fid, '    v = "%s";\n', toolboxVersion);
    fprintf(fid, 'end\n');
    fclose(fid);

    % --- Step 2: Bundle web assets into .mat ---
    % packageToolbox silently drops .html/.css/.js files, so we embed them
    % in a .mat file that terminal.m extracts at runtime.
    run(fullfile(projectDir, 'build', 'build_assets.m'));

    % --- Step 3: Build .mltbx ---
    % File Exchange shows the package README, which must be inside the
    % package. Without one, R2026b generates a README from Description.
    readmeFile = fullfile(toolboxDir, 'README.md');
    copyfile(fullfile(projectDir, 'README.md'), readmeFile);
    removeReadme = onCleanup(@() delete(readmeFile));

    opts = matlab.addons.toolbox.ToolboxOptions(toolboxDir, ...
        '9e8f4a2b-3c1d-4e5f-a6b7-8c9d0e1f2a3b');

    % Display name, also the File Exchange title.
    opts.ToolboxName = 'Terminal in MATLAB';
    % File Exchange publishes the package under this name; "Terminal" is
    % taken by another package. Releases before R2026b don't write
    % package metadata, and File Exchange derives the same name.
    if isprop(opts, 'PackageName')
        opts.PackageName = 'terminal_in_matlab';
    end
    % Must be a version ToolboxOptions accepts (semver on R2026b+);
    % invalid tags fail the build rather than being rewritten.
    opts.ToolboxVersion = toolboxVersion;
    opts.Summary = 'Embedded system terminal for MATLAB';
    opts.Description = ['Run system commands, git, docker, and CLI tools ' ...
        'directly inside the MATLAB Desktop. ' ...
        'Supports multiple tabs, MATLAB theme integration, ' ...
        'and docked or floating windows.'];
    opts.AuthorName = 'The MathWorks, Inc.';
    opts.AuthorEmail = 'support@mathworks.com';
    opts.MinimumMatlabRelease = 'R2024b';
    opts.MaximumMatlabRelease = '';
    opts.ToolboxMatlabPath = toolboxDir;
    if isprop(opts, 'Readme')
        opts.Readme = readmeFile;
    end
    opts.ToolboxImageFile = fullfile(toolboxDir, 'images', 'matlab-terminal.jpeg');
    opts.ToolboxGettingStartedGuide = fullfile(toolboxDir, 'doc', 'GettingStarted.mlx');
    opts.AppGalleryFiles = fullfile(toolboxDir, 'openTerminal.m');
    opts.OutputFile = outputFile;

    matlab.addons.toolbox.packageToolbox(opts);
    fprintf('Packaged: %s\n', outputFile);
end

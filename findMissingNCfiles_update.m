% findMissingNCfiles_update.m
% Reads subset.txt, checks whether files exist locally,
% and writes missing download links to subset_missing.txt

clear

%% USER SETTINGS
subsetFile = './MERRAdata/subset.txt';        % input list
missingFile = './MERRAdata/subset_missing.txt'; % output list
dataDir = './MERRAdata';                   % directory where files should exist

%% Read URL list
fid = fopen(subsetFile,'r');
urls = textscan(fid,'%s','Delimiter','\n');
fclose(fid);

urls = urls{1};

%% Open output file
fid_out = fopen(missingFile,'w');

missingCount = 0;

for i = 1:length(urls)

    line = urls{i};

    % Extract filename from LABEL=... parameter
    token = regexp(line,'LABEL=([^&]+)','tokens');

    if isempty(token)
        continue
    end

    filename = token{1}{1};

    % Full local path
    localFile = fullfile(dataDir, filename);

    % Check if file exists
    if ~exist(localFile,'file')
        fprintf(fid_out,'%s\n',line);
        missingCount = missingCount + 1;
    end

end

fclose(fid_out);

fprintf('Checked %d files\n', length(urls));
fprintf('Missing %d files written to %s\n', missingCount, missingFile);
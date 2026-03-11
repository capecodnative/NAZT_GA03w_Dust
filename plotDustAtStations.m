function h = plotDustAtStations(DustAtStations,varName,doLog,userXlims,userYlims)
% plotDustAtStations
% Plot DustAtStations on a map with colored points and station labels.
% Uses higher-quality land polygons when available.
%
% Example:
%   plotDustAtStations(DustAtStations,'DustMonth',false)
%   plotDustAtStations(DustAtStations,'DustYear25',true)

if nargin < 3 || isempty(doLog)
    doLog = false;
end
if nargin < 5
    doXlim = false;
    doYlim = false;
else
    doXlim = true;
    doYlim = true;
end

varName = char(varName);

reqVars = {'Lon','Lat','StnNbr',varName};
for k = 1:numel(reqVars)
    if ~ismember(reqVars{k},DustAtStations.Properties.VariableNames)
        error('DustAtStations is missing variable "%s".',reqVars{k});
    end
end

lon = DustAtStations.Lon(:);
lat = DustAtStations.Lat(:);
stn = DustAtStations.StnNbr(:);
val = DustAtStations.(varName);

if ~isnumeric(val)
    error('Variable "%s" must be numeric.',varName);
end
val = val(:);

if doLog
    val(val<=0) = NaN;
    val = log10(val);
    cLabel = ['log_{10}(' varName ')'];
else
    cLabel = varName;
end

good = isfinite(lon) & isfinite(lat) & isfinite(val) & isfinite(stn);
lonp = lon(good);
latp = lat(good);
valp = val(good);
stnp = stn(good);

if isempty(lonp)
    error('No finite data available to plot.');
end

%% Limits with 10% padding
lonmin = min(lonp);
lonmax = max(lonp);
latmin = min(latp);
latmax = max(latp);

dlon = lonmax - lonmin;
dlat = latmax - latmin;

if dlon == 0, dlon = 1; end
if dlat == 0, dlat = 1; end

lonpad = 0.10 * dlon;
latpad = 0.10 * dlat;

lonlim = [lonmin-lonpad, lonmax+lonpad];
latlim = [latmin-latpad, latmax+latpad];

%% Figure
figure
ax = axes;
hold(ax,'on')

% Ocean background
set(ax,'Color',[1 1 1])

%% Higher-quality land background if available
usedHighQuality = false;
try
    land = shaperead('landareas','UseGeoCoords',true);
    for k = 1:numel(land)
        patch(ax, land(k).Lon, land(k).Lat, [0.85 0.85 0.85], ...
            'EdgeColor', [0.5 0.5 0.5], 'LineWidth', 0.5);
    end
    usedHighQuality = true;
catch
    % Fallback to built-in coarse coastline
end

if ~usedHighQuality
    coast = load('coastlines');
    patch(ax, coast.coastlon, coast.coastlat, [0.85 0.85 0.85], ...
        'EdgeColor', [0.5 0.5 0.5], 'LineWidth', 0.5);
end

%% Stations
h.scatter = scatter(ax, lonp, latp, 70, valp, 'filled', ...
    'MarkerEdgeColor','k');

%% Labels to left of points
xoff = 0.01 * dlon;
h.text = text(ax, lonp - xoff, latp, string(stnp), ...
    'HorizontalAlignment','right', ...
    'VerticalAlignment','middle', ...
    'FontSize',8, ...
    'Color','k');

%% Axes formatting
if ~doXlim
    xlim(ax, lonlim);
else
    xlim(ax, userXlims);
end
if ~doYlim
    ylim(ax, latlim);
else
    ylim(ax, userYlims);
end

xlabel(ax,'Longitude')
ylabel(ax,'Latitude')
title(ax,['DustAtStations: ' strrep(cLabel,'_','\_')])

grid(ax,'on')
box(ax,'on')

% Important: do NOT use axis equal here
set(ax,'YDir','normal')
axis(ax,'manual')

h.cb = colorbar(ax);
ylabel(h.cb,cLabel,'Interpreter','tex')

h.ax = ax;
end
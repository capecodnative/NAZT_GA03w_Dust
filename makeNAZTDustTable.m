n = height(NAZT);

templon = fLon(:);
templat = fLat(:);

DustDay      = nan(n,1);
DustDay25    = nan(n,1);
DustWeek     = nan(n,1);
DustWeek25   = nan(n,1);
DustMonth    = nan(n,1);
DustMonth25  = nan(n,1);
DustYear     = nan(n,1);
DustYear25   = nan(n,1);
Dust2Year    = nan(n,1);
Dust2Year25  = nan(n,1);

DustDate = dateshift(Dust.Date,'start','day');

for i = 1:n

    stlon = NAZT.Lon(i);
    stlat = NAZT.Lat(i);
    stday = dateshift(NAZT.DateTime2(i),'start','day');

    % nearest grid indices
    [~,ix] = min(abs(templon - stlon));
    [~,iy] = min(abs(templat - stlat));

    % 3x3 neighborhood around nearest point
    ixr = max(ix-1,1):min(ix+1,numel(templon));
    iyr = max(iy-1,1):min(iy+1,numel(templat));

    % time windows
    ind_day   = find(DustDate == stday);
    ind_week  = find(DustDate <  stday & DustDate >= stday - days(7));
    ind_month = find(DustDate <  stday & DustDate >= stday - days(30));
    ind_year  = find(DustDate <  stday & DustDate >= stday - days(365));
    ind_2yr   = find(DustDate <  stday & DustDate >= stday - days(730));

    % same day
    if ~isempty(ind_day)
        vals = nan(numel(ind_day),1);
        vals25 = nan(numel(ind_day),1);
        for k = 1:numel(ind_day)
            A   = Dust.DustSurf{ind_day(k)};
            A25 = Dust.DustSurf25{ind_day(k)};
            vals(k)   = mean(A(ixr,iyr),'all','omitnan');
            vals25(k) = mean(A25(ixr,iyr),'all','omitnan');
        end
        DustDay(i)   = mean(vals,'omitnan');
        DustDay25(i) = mean(vals25,'omitnan');
    end

    % preceding week
    if ~isempty(ind_week)
        vals = nan(numel(ind_week),1);
        vals25 = nan(numel(ind_week),1);
        for k = 1:numel(ind_week)
            A   = Dust.DustSurf{ind_week(k)};
            A25 = Dust.DustSurf25{ind_week(k)};
            vals(k)   = mean(A(ixr,iyr),'all','omitnan');
            vals25(k) = mean(A25(ixr,iyr),'all','omitnan');
        end
        DustWeek(i)   = mean(vals,'omitnan');
        DustWeek25(i) = mean(vals25,'omitnan');
    end

    % preceding month
    if ~isempty(ind_month)
        vals = nan(numel(ind_month),1);
        vals25 = nan(numel(ind_month),1);
        for k = 1:numel(ind_month)
            A   = Dust.DustSurf{ind_month(k)};
            A25 = Dust.DustSurf25{ind_month(k)};
            vals(k)   = mean(A(ixr,iyr),'all','omitnan');
            vals25(k) = mean(A25(ixr,iyr),'all','omitnan');
        end
        DustMonth(i)   = mean(vals,'omitnan');
        DustMonth25(i) = mean(vals25,'omitnan');
    end

    % preceding year
    if ~isempty(ind_year)
        vals = nan(numel(ind_year),1);
        vals25 = nan(numel(ind_year),1);
        for k = 1:numel(ind_year)
            A   = Dust.DustSurf{ind_year(k)};
            A25 = Dust.DustSurf25{ind_year(k)};
            vals(k)   = mean(A(ixr,iyr),'all','omitnan');
            vals25(k) = mean(A25(ixr,iyr),'all','omitnan');
        end
        DustYear(i)   = mean(vals,'omitnan');
        DustYear25(i) = mean(vals25,'omitnan');
    end

    % preceding two years
    if ~isempty(ind_2yr)
        vals = nan(numel(ind_2yr),1);
        vals25 = nan(numel(ind_2yr),1);
        for k = 1:numel(ind_2yr)
            A   = Dust.DustSurf{ind_2yr(k)};
            A25 = Dust.DustSurf25{ind_2yr(k)};
            vals(k)   = mean(A(ixr,iyr),'all','omitnan');
            vals25(k) = mean(A25(ixr,iyr),'all','omitnan');
        end
        Dust2Year(i)   = mean(vals,'omitnan');
        Dust2Year25(i) = mean(vals25,'omitnan');
    end
end

DustAtStations = table( ...
    NAZT.StnNbr, ...
    NAZT.Lat, ...
    NAZT.Lon, ...
    NAZT.DateTime2, ...
    DustDay, DustDay25, ...
    DustWeek, DustWeek25, ...
    DustMonth, DustMonth25, ...
    DustYear, DustYear25, ...
    Dust2Year, Dust2Year25, ...
    'VariableNames', ...
    {'StnNbr','Lat','Lon','DateTime2', ...
     'DustDay','DustDay25', ...
     'DustWeek','DustWeek25', ...
     'DustMonth','DustMonth25', ...
     'DustYear','DustYear25', ...
     'Dust2Year','Dust2Year25'});
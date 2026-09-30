%% Sensor Logger
%
% Commands:
%   V = View current readings (Print to console)
%   L = Log current measurement
%   C = Continuous Log (until 's' is pressed, 'm' to mark/highlight)
%   P = Plot selected sensor
%   S = Select sensor
%   R = Reset buffer
%   Q = Quit
%
% Serial data is continuously received through a callback.
clear;
clc;

%% Globals used by serial callback
global sp
global NS NSNSCAP NEXTCAP expected_rxbytes
global latestSensor latestIdac latestCap latestExtCap
global logBuffer isLogging

%% Configuration
NS = 12;          % 6 sensors + 6 references
NSNSCAP = 18;     % RX, REF, TX capacitances
NEXTCAP = 3;      % External capacitances
expected_rxbytes = ...
      2*NS ...
    + NS ...
    + 4*NSNSCAP ...
    + 4*NEXTCAP ...
    + 3;

%% Latest received measurement
latestSensor = zeros(NS,1);
latestIdac   = zeros(NS,1);
latestCap    = zeros(NSNSCAP,1);
latestExtCap = zeros(NEXTCAP,1);

%% Logged buffer & Background State
logBuffer = struct( ...
    'sensor',{}, ...
    'idac',{}, ...
    'cap',{}, ...
    'extcap',{}, ...
    'timestamp',{}, ...
    'isManual',{});  
isLogging = false;   % Flag for continuous background logging

%% Default selected sensor
selectedSensor = 1;

%% Serial Port Setup
%instrreset;
sp = serialport( ...
    'COM11', ...
    115200, ...
    'StopBits',1, ...
    'DataBits',8, ...
    'Timeout',1);
configureTerminator(sp,"CR/LF");
configureCallback(sp,"terminator",@myreadserialport);
flush(sp);

fprintf('\n');
fprintf('=========================================\n');
fprintf('Current Sensor : %d\n', selectedSensor);
fprintf('=========================================\n');
fprintf('S = Select Sensor (1-6)\n');
fprintf('V = View Current Readings\n');
fprintf('L = Log Measurement (Single)\n');
fprintf('C = Continuous Log (''s'' to stop, ''m'' to highlight)\n');
fprintf('P = Plot Buffer\n');
fprintf('R = Reset Buffer\n');
fprintf('Q = Quit\n');
fprintf('=========================================\n\n');

%% Main Loop
while true
    cmd = upper(strtrim(input('Command: ','s')));
    switch cmd
        case 'S'
            fprintf('\nAvailable Sensors:\n');
            for i = 1:6
                fprintf('  Sensor %d\n',i);
            end
            s = input('Select sensor (1-6): ');
            if isnumeric(s) && isscalar(s) && s >= 1 && s <= 6
                selectedSensor = s;
                fprintf('Selected Sensor %d\n\n',selectedSensor);
            else
                fprintf('Invalid selection.\n\n');
            end
            
        case 'V'
            % Calculate indices
            sensorIdx = selectedSensor*2 - 1;
            refIdxRaw = selectedSensor*2;
            rxIdx     = selectedSensor*3 - 2;
            refIdx    = selectedSensor*3 - 1;
            txIdx     = selectedSensor*3;
            
            fprintf('\n--- Live Readings (Sensor %d) ---\n', selectedSensor);
            fprintf('TX cap: %.3f pf\n', double(latestCap(txIdx))/1000);
            fprintf('RX cap: %.3f pf, IDAC: %d\n', double(latestCap(rxIdx))/1000, latestIdac(sensorIdx));
            fprintf('Sensor raw count: %.3f\n', double(latestSensor(sensorIdx)));
            fprintf('Ref cap: %.3f pf, IDAC: %d\n', double(latestCap(refIdx))/1000, latestIdac(refIdxRaw));
            fprintf('Reference raw count: %.3f\n\n', double(latestSensor(refIdxRaw)));
            
        case 'L'
            sample.sensor    = latestSensor;
            sample.idac      = latestIdac;
            sample.cap       = latestCap;
            sample.extcap    = latestExtCap;
            sample.timestamp = datetime("now");
            sample.isManual  = true; % Marked as manual
            logBuffer(end+1) = sample;
            
            % Calculate indices for printing
            sensorIdx = selectedSensor*2 - 1;
            refIdxRaw = selectedSensor*2;
            rxIdx     = selectedSensor*3 - 2;
            refIdx    = selectedSensor*3 - 1;
            txIdx     = selectedSensor*3;
            
            fprintf('\nLogged sample %d:\n', length(logBuffer));
            fprintf('TX cap: %.3f pf\n', double(latestCap(txIdx))/1000);
            fprintf('RX cap: %.3f pf, IDAC: %d\n', double(latestCap(rxIdx))/1000, latestIdac(sensorIdx));
            fprintf('Sensor raw count: %.3f\n', double(latestSensor(sensorIdx)));
            fprintf('Ref cap: %.3f pf, IDAC: %d\n', double(latestCap(refIdx))/1000, latestIdac(refIdxRaw));
            fprintf('Reference raw count: %.3f\n\n', double(latestSensor(refIdxRaw)));
            
        case 'C'
            fprintf('\nContinuous logging started...\n');
            fprintf('Data is being recorded in the background.\n');
            fprintf('Type ''m'' and press Enter to manually highlight a reading.\n');
            fprintf('Type ''s'' and press Enter to STOP and save to CSV.\n\n');
            
            isLogging = true;
            
            % Block main thread until user types 's'
            while true
                strCmd = lower(strtrim(input('','s')));
                if strcmp(strCmd, 's')
                    isLogging = false;
                    fprintf('Stopped continuous logging.\n');
                    break;
                elseif strcmp(strCmd, 'm')
                    if ~isempty(logBuffer)
                        % Flag the most recent background capture as a manual highlight
                        logBuffer(end).isManual = true;
                        
                        % Extract the exact sample we just flagged
                        markedSample = logBuffer(end);
                        
                        % Calculate indices for printing
                        sensorIdx = selectedSensor*2 - 1;
                        refIdxRaw = selectedSensor*2;
                        rxIdx     = selectedSensor*3 - 2;
                        refIdx    = selectedSensor*3 - 1;
                        txIdx     = selectedSensor*3;
                        
                        % Display the highlighted reading
                        fprintf('\n--> Highlighted capture %d:\n', length(logBuffer));
                        fprintf('TX cap: %.3f pf\n', double(markedSample.cap(txIdx))/1000);
                        fprintf('RX cap: %.3f pf, IDAC: %d\n', double(markedSample.cap(rxIdx))/1000, markedSample.idac(sensorIdx));
                        fprintf('Sensor raw count: %.3f\n', double(markedSample.sensor(sensorIdx)));
                        fprintf('Ref cap: %.3f pf, IDAC: %d\n', double(markedSample.cap(refIdx))/1000, markedSample.idac(refIdxRaw));
                        fprintf('Reference raw count: %.3f\n\n', double(markedSample.sensor(refIdxRaw)));
                    else
                        fprintf('--> Buffer empty, waiting for first capture...\n');
                    end
                end
            end
            
            % Auto-save to CSV after stopping
            saveBufferToCSV();
            
        case 'P'
            if isempty(logBuffer)
                fprintf('Buffer is empty.\n');
            else
                plotBuffer(logBuffer,selectedSensor);
                
                % Variables extracted for workspace use
                nSamples = length(logBuffer);
                sensorData = zeros(12, nSamples);
                for k = 1:nSamples
                    sensorData(:,k) = logBuffer(k).sensor;
                end
                sensorIdx = selectedSensor*2 - 1;
                refIdxRaw = selectedSensor*2;
                allSensorReadings = sensorData(sensorIdx, :);
                allRefReadings    = sensorData(refIdxRaw, :);
                myRawData = allSensorReadings';
            end
            
        case 'R'
            logBuffer = struct( ...
                'sensor',{}, ...
                'idac',{}, ...
                'cap',{}, ...
                'extcap',{}, ...
                'timestamp',{}, ...
                'isManual',{});
            fprintf('Buffer cleared.\n');
            
        case 'Q'
            break;
            
        otherwise
            fprintf('\nValid Commands:\n');
            fprintf('S = Select Sensor\n');
            fprintf('V = View Current Readings\n');
            fprintf('L = Log Measurement (Single)\n');
            fprintf('C = Continuous Log\n');
            fprintf('P = Plot Buffer\n');
            fprintf('R = Reset Buffer\n');
            fprintf('Q = Quit\n\n');
    end
end

%% Cleanup
try
    configureCallback(sp,"off");
    delete(sp);
catch
end
fprintf('Application closed.\n');

%% =====================================================================
%% Save Buffer to CSV
%% =====================================================================
function saveBufferToCSV()
    global logBuffer
    
    N = length(logBuffer);
    if N == 0
        fprintf('Buffer is empty. No CSV created.\n');
        return;
    end
    
    % Generate unique filename based on current timestamp
    timestampStr = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    filename = sprintf('sensor_log_%s.csv', timestampStr);
    
    try
        % Preallocate arrays to ensure exact row counts
        timestamps   = NaT(N, 1);
        isManualData = zeros(N, 1);
        sensorData   = zeros(N, 12);
        idacData     = zeros(N, 12);
        capData      = zeros(N, 18);
        extcapData   = zeros(N, 3);
        
        % Safely extract data, forcing each sample into a row
        for i = 1:N
            timestamps(i)    = logBuffer(i).timestamp;
            isManualData(i)  = logBuffer(i).isManual;
            sensorData(i, :) = logBuffer(i).sensor(:)';
            idacData(i, :)   = logBuffer(i).idac(:)';
            capData(i, :)    = logBuffer(i).cap(:)';
            extcapData(i, :) = logBuffer(i).extcap(:)';
        end
        
        % Combine into a table
        T = table(timestamps, isManualData, sensorData, idacData, capData, extcapData);
        
        % Write to local CSV
        writetable(T, filename);
        fprintf('Successfully saved %d samples to: %s\n\n', N, filename);
    catch ME
        fprintf('Error saving to CSV: %s\n\n', ME.message);
    end
end

%% =====================================================================
%% Serial Receive Callback
%% =====================================================================
function myreadserialport(src,~)
    global NS NSNSCAP NEXTCAP expected_rxbytes
    global latestSensor latestIdac latestCap latestExtCap
    global logBuffer isLogging
    
    if src.NumBytesAvailable ~= expected_rxbytes
        fprintf('Skipping frame (%d bytes)\n', ...
            src.NumBytesAvailable);
        if src.NumBytesAvailable > 0
            read(src,src.NumBytesAvailable,"int8");
        end
        return;
    end
    
    try
        latestSensor = read(src,NS,"int16");
        latestIdac   = read(src,NS,"int8");
        latestCap    = read(src,NSNSCAP,"int32");
        latestExtCap = read(src,NEXTCAP,"int32");
        read(src,3,"int8");
        
        % If continuous logging is active, automatically append to buffer
        if isLogging
            sample.sensor    = latestSensor;
            sample.idac      = latestIdac;
            sample.cap       = latestCap;
            sample.extcap    = latestExtCap;
            sample.timestamp = datetime("now");
            sample.isManual  = false; % Background captures are not bolded by default
            logBuffer(end+1) = sample;
        end
        
    catch ME
        fprintf('Serial Error: %s\n',ME.message);
    end
end

%% =====================================================================
%% Plot Selected Sensor
%% =====================================================================
function plotBuffer(logBuffer,selectedSensor)
    nSamples = length(logBuffer);
    sensorData = zeros(12,nSamples);
    idacData   = zeros(12,nSamples);
    capData    = zeros(18,nSamples);
    
    for k = 1:nSamples
        sensorData(:,k) = logBuffer(k).sensor;
        idacData(:,k)   = logBuffer(k).idac;
        capData(:,k)    = logBuffer(k).cap;
    end
    
    % Find indices of manual/highlighted readings
    manualIdx = find([logBuffer.isManual]); 
    
    sensorIdx = selectedSensor*2 - 1;
    refIdxRaw = selectedSensor*2;
    rxIdx  = selectedSensor*3 - 2;
    refIdx = selectedSensor*3 - 1;
    txIdx  = selectedSensor*3;
    
    figure(1);
    clf;
    
    %% Raw Sensor Count
    subplot(2,2,1)
    plot(sensorData(sensorIdx,:),'-o','LineWidth',1.5);
    hold on;
    if ~isempty(manualIdx)
        % Plot bold red circles over the manual captures
        plot(manualIdx, sensorData(sensorIdx, manualIdx), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'LineWidth', 1.5);
    end
    grid on;
    title(sprintf('Sensor %d Raw Count',selectedSensor));
    xlabel('Capture');
    ylabel('Count');
    
    %% Reference Raw Count
    subplot(2,2,2)
    plot(sensorData(refIdxRaw,:),'-o','LineWidth',1.5);
    hold on;
    if ~isempty(manualIdx)
        plot(manualIdx, sensorData(refIdxRaw, manualIdx), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'LineWidth', 1.5);
    end
    grid on;
    title(sprintf('Reference %d Raw Count',selectedSensor));
    xlabel('Capture');
    ylabel('Count');
    
    %% Capacitances
    subplot(2,2,3)
    plot(capData(rxIdx,:)/1000,'-o','LineWidth',1.5);
    hold on;
    plot(capData(refIdx,:)/1000,'-o','LineWidth',1.5);
    plot(capData(txIdx,:)/1000,'-o','LineWidth',1.5);
    
    % Highlight capacitances (using red markers for all 3 traces if marked)
    if ~isempty(manualIdx)
        plot(manualIdx, capData(rxIdx, manualIdx)/1000, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
        plot(manualIdx, capData(refIdx, manualIdx)/1000, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
        plot(manualIdx, capData(txIdx, manualIdx)/1000, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
    end
    
    grid on;
    legend('RX','REF','TX','Location','best');
    title(sprintf('Sensor %d Capacitance',selectedSensor));
    xlabel('Capture');
    ylabel('pF');
    
    %% Statistics Panel
    subplot(2,2,4)
    axis off
    rxMean  = mean(capData(rxIdx,:))/1000;
    refMean = mean(capData(refIdx,:))/1000;
    txMean  = mean(capData(txIdx,:))/1000;
    sensorMean = mean(sensorData(sensorIdx,:));
    refRawMean = mean(sensorData(refIdxRaw,:));
    sensorIdacMean = mean(idacData(sensorIdx,:));
    refIdacMean    = mean(idacData(refIdxRaw,:));
    
    text(0, 0.9, sprintf('Sensor %d Summary',selectedSensor), 'FontSize',12,'FontWeight','bold');
    text(0, 0.75, sprintf('RX Cap      : %.3f pF',rxMean));
    text(0, 0.60, sprintf('REF Cap     : %.3f pF',refMean));
    text(0, 0.45, sprintf('TX Cap      : %.3f pF',txMean));
    text(0, 0.30, sprintf('Sensor Raw  : %.1f',sensorMean));
    text(0, 0.15, sprintf('Reference Raw : %.1f',refRawMean));
    text(0, 0.00, sprintf('Sensor IDAC : %.1f',sensorIdacMean));
    text(0, -0.15, sprintf('Reference IDAC : %.1f',refIdacMean));
    if ~isempty(manualIdx)
        text(0, -0.35, sprintf('Highlighted Manual Captures: %d', length(manualIdx)), 'Color', 'red', 'FontWeight', 'bold');
    end
    
    sgtitle(sprintf('Sensor %d Analysis (%d Captures)', selectedSensor, nSamples));
end
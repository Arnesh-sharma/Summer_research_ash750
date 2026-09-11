%% Sensor Logger
%
% Commands:
%   L = Log current measurement
%   P = Plot selected sensor
%   S = Select sensor
%   R = Reset buffer
%   Q = Quit
%
% Serial data is continuously received through a callback.
% Press L to capture the latest received measurement.

clear;
clc;

%% Globals used by serial callback

global sp
global NS NSNSCAP NEXTCAP expected_rxbytes

global latestSensor
global latestIdac
global latestCap
global latestExtCap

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

%% Logged buffer

logBuffer = struct( ...
    'sensor',{}, ...
    'idac',{}, ...
    'cap',{}, ...
    'extcap',{}, ...
    'timestamp',{});

%% Default selected sensor

selectedSensor = 1;

%% Serial Port Setup

instrreset;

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
fprintf('L = Log Measurement\n');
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

        case 'L'

            sample.sensor    = latestSensor;
            sample.idac      = latestIdac;
            sample.cap       = latestCap;
            sample.extcap    = latestExtCap;
            sample.timestamp = datetime("now");

            logBuffer(end+1) = sample;

            fprintf('Logged sample %d\n',length(logBuffer));

        case 'P'

            if isempty(logBuffer)

                fprintf('Buffer is empty.\n');

            else

                plotBuffer(logBuffer,selectedSensor);

                %not my code
                nSamples = length(logBuffer);
                sensorData = zeros(12, nSamples);
                for k = 1:nSamples
                    sensorData(:,k) = logBuffer(k).sensor;
                end
                
                % 3. Calculate the correct indices for the selected sensor
                sensorIdx = selectedSensor*2 - 1;
                refIdxRaw = selectedSensor*2;
                
                % 4. Extract ALL the raw readings for the selected sensor
                allSensorReadings = sensorData(sensorIdx, :);
                allRefReadings    = sensorData(refIdxRaw, :);
                
                % 5. Save them side-by-side in a permanent workspace variable
                % (We use ' to flip them into vertical columns)
                myRawData = allSensorReadings';

            end

        case 'R'

            logBuffer = struct( ...
                'sensor',{}, ...
                'idac',{}, ...
                'cap',{}, ...
                'extcap',{}, ...
                'timestamp',{});

            fprintf('Buffer cleared.\n');

        case 'Q'

            break;

        otherwise

            fprintf('\nValid Commands:\n');
            fprintf('S = Select Sensor\n');
            fprintf('L = Log Measurement\n');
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
%% Serial Receive Callback
%% =====================================================================

function myreadserialport(src,~)

global NS NSNSCAP NEXTCAP expected_rxbytes

global latestSensor
global latestIdac
global latestCap
global latestExtCap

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

grid on;

title(sprintf('Sensor %d Raw Count',selectedSensor));
xlabel('Capture');
ylabel('Count');

%% Reference Raw Count

subplot(2,2,2)

plot(sensorData(refIdxRaw,:),'-o','LineWidth',1.5);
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

text(0,0.9,sprintf('Sensor %d Summary',selectedSensor), ...
    'FontSize',12,'FontWeight','bold');

text(0,0.75,sprintf('RX Cap      : %.3f pF',rxMean));
text(0,0.60,sprintf('REF Cap     : %.3f pF',refMean));
text(0,0.45,sprintf('TX Cap      : %.3f pF',txMean));

text(0,0.30,sprintf('Sensor Raw  : %.1f',sensorMean));
text(0,0.15,sprintf('Reference Raw : %.1f',refRawMean));

text(0,0.00,sprintf('Sensor IDAC : %.1f',sensorIdacMean));
text(0,-0.15,sprintf('Reference IDAC : %.1f',refIdacMean));

sgtitle(sprintf('Sensor %d Analysis (%d Captures)', ...
    selectedSensor,nSamples));

end
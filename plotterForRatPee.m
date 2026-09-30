%% Plot Sensor CSV Log
clear; clc;
% 1. Select the CSV file
[filename, filepath] = uigetfile('*.csv', 'Select the sensor log CSV file');
if isequal(filename, 0)
    disp('User canceled file selection.');
    return;
end
fullpath = fullfile(filepath, filename);
fprintf('Loading %s...\n', filename);
% 2. Read the CSV data
data = readtable(fullpath);
nSamples = height(data);
fprintf('Loaded %d samples.\n', nSamples);
% 3. Reconstruct arrays
varNames = data.Properties.VariableNames;
sensorCols = startsWith(varNames, 'sensorData');
idacCols   = startsWith(varNames, 'idacData');
capCols    = startsWith(varNames, 'capData');
% Extract the numeric matrices and transpose them to match original (Rows x N) layout
sensorData = data{:, sensorCols}'; 
idacData   = data{:, idacCols}';
capData    = data{:, capCols}';
% Create an array for the X-axis (Capture counts instead of time)
captures = 1:nSamples;
% 4. Select which sensor to plot
selectedSensor = input('\nEnter sensor number to plot (1-6) [default: 1]: ');
if isempty(selectedSensor) || selectedSensor < 1 || selectedSensor > 6
    selectedSensor = 1;
end
% 5. Select plot type
fprintf('\nSelect Plot Type:\n');
fprintf('  1 = All (4-Panel Dashboard)\n');
fprintf('  2 = Sensor Raw Count Only\n');
fprintf('  3 = Reference Raw Count Only\n');
fprintf('  4 = Capacitance Only\n');
plotChoice = input('Enter choice (1-4) [default: 1]: ');
if isempty(plotChoice) || plotChoice < 1 || plotChoice > 4
    plotChoice = 1;
end
% Calculate indices based on the selected sensor
sensorIdx = selectedSensor * 2 - 1;
refIdxRaw = selectedSensor * 2;
rxIdx     = selectedSensor * 3 - 2;
refIdx    = selectedSensor * 3 - 1;
txIdx     = selectedSensor * 3;
% 6. Generate the Plot
figure('Name', sprintf('CSV Data - Sensor %d', selectedSensor), 'NumberTitle', 'off', 'Position', [100, 100, 1000, 600]);
clf;
switch plotChoice
    case 1
        % --- ALL (4-Panel Dashboard) ---
        
        % Raw Sensor Count
        subplot(2,2,1)
        plot(captures, sensorData(sensorIdx,:), '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        grid on;
        title(sprintf('Sensor %d Raw Count', selectedSensor));
        xlabel('Capture');
        ylabel('Count');
        % Reference Raw Count
        subplot(2,2,2)
        plot(captures, sensorData(refIdxRaw,:), '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        grid on;
        title(sprintf('Reference %d Raw Count', selectedSensor));
        xlabel('Capture');
        ylabel('Count');
        % Capacitances
        subplot(2,2,3)
        plot(captures, capData(rxIdx,:)/1000, '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        hold on;
        plot(captures, capData(refIdx,:)/1000, '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        plot(captures, capData(txIdx,:)/1000, '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        grid on;
        legend('RX', 'REF', 'TX', 'Location', 'best');
        title(sprintf('Sensor %d Capacitance', selectedSensor));
        xlabel('Capture');
        ylabel('pF');
        % Statistics Panel
        subplot(2,2,4)
        axis off
        rxMean  = mean(capData(rxIdx,:)) / 1000;
        refMean = mean(capData(refIdx,:)) / 1000;
        txMean  = mean(capData(txIdx,:)) / 1000;
        sensorMean     = mean(sensorData(sensorIdx,:));
        refRawMean     = mean(sensorData(refIdxRaw,:));
        sensorIdacMean = mean(idacData(sensorIdx,:));
        refIdacMean    = mean(idacData(refIdxRaw,:));
        text(0, 0.9, sprintf('Sensor %d Summary', selectedSensor), 'FontSize', 12, 'FontWeight', 'bold');
        text(0, 0.75, sprintf('RX Cap      : %.3f pF', rxMean));
        text(0, 0.60, sprintf('REF Cap     : %.3f pF', refMean));
        text(0, 0.45, sprintf('TX Cap      : %.3f pF', txMean));
        text(0, 0.30, sprintf('Sensor Raw  : %.1f', sensorMean));
        text(0, 0.15, sprintf('Reference Raw : %.1f', refRawMean));
        text(0, 0.00, sprintf('Sensor IDAC : %.1f', sensorIdacMean));
        text(0, -0.15, sprintf('Reference IDAC : %.1f', refIdacMean));
        sgtitle(sprintf('Offline Analysis: %s (Sensor %d)', filename, selectedSensor), 'Interpreter', 'none');
        
    case 2
        % --- Sensor Raw Count ONLY ---
        plot(captures, sensorData(sensorIdx,:), '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        grid on;
        title(sprintf('Offline Analysis: %s\nSensor %d Raw Count', filename, selectedSensor), 'Interpreter', 'none');
        xlabel('Capture');
        ylabel('Count');
        
    case 3
        % --- Reference Raw Count ONLY ---
        plot(captures, sensorData(refIdxRaw,:), '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        grid on;
        title(sprintf('Offline Analysis: %s\nReference %d Raw Count', filename, selectedSensor), 'Interpreter', 'none');
        xlabel('Capture');
        ylabel('Count');
        
    case 4
        % --- Capacitance ONLY ---
        plot(captures, capData(rxIdx,:)/1000, '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        hold on;
        plot(captures, capData(refIdx,:)/1000, '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        plot(captures, capData(txIdx,:)/1000, '-o', 'LineWidth', 1.5, 'MarkerSize', 4);
        grid on;
        legend('RX', 'REF', 'TX', 'Location', 'best');
        title(sprintf('Offline Analysis: %s\nSensor %d Capacitance', filename, selectedSensor), 'Interpreter', 'none');
        xlabel('Capture');
        ylabel('pF');
end
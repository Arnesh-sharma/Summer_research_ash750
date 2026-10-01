
global sp NS NV NSNSCAP NEXTCAP HEADER TAILER expected_rxbytes count raw data sensorvalues idac capacitor_value ext_capacitor_values value plottype mode
% 
mode = 3; 
NS = 12;    % number of sensors;
NV = 100;    % Number of values
NSNSCAP = 18;
NEXTCAP = 3;
HEADER = [0xff 0xff];
TAILER = [0xff 0xff];
plottype = "sensor"; % sensor, sensor_cap, ext_cap 


% HEADER + RAW + IDAC + CAP + EXT_CAP + TAILER + 0xFF + CR + LF
expected_rxbytes = 0 + 2*NS + NS + 4*NSNSCAP + 4*NEXTCAP + 0 + 3;

count = 0;
raw = zeros(2*NS+NSNSCAP+NEXTCAP,1);
sensorvalues = zeros(NS,NV);
idac = zeros(NS,NV);
capacitor_value = zeros(NSNSCAP,NV);
ext_capacitor_values = zeros(NEXTCAP,NV);
data = zeros(2*NS+NSNSCAP+NEXTCAP, NV);
value = zeros(NS,1);
instrreset;

%sp = serialport('/dev/cu.usbmodem213201',115200,'StopBits', 1,'Databits',8,'Timeout',2);
%sp = serialport('/dev/cu.usbmodem21301',115200,'StopBits', 1,'Databits',8,'Timeout',2);
% sp = serialport('COM36',9600,'StopBits', 1,'Databits',8,'Timeout',2);
% sp = serialport('/dev/cu.usbserial-A50285BI',115200,'StopBits', 1,'Databits',8,'Timeout',1);
sp = serialport('COM11',115200,'StopBits', 1,'Databits',8,'Timeout',1);

configureTerminator(sp,"CR/LF");
configureCallback(sp,"terminator",@myreadserialport)
sp.flush

T = timer('TimerFcn',@myplot6x4);
T.Period = 2;
T.StartDelay = 2;
T.BusyMode = 'drop';
T.ExecutionMode = 'fixedRate';
start(T);

while (1)
   line = input('ms:','s');
   if (strcmp(line,'q') == 1)
%       clear sp;
       sp.delete
       stop(T);
       break;
   else
        disp("No UI ");
   end
end


sp.delete;

% Determine sensor capacitances
idx = 1:3:18;
rxcap = mean(capacitor_value(idx,1:count),2);
idx = 2:3:18;
refcap = mean(capacitor_value(idx,1:count),2);
idx = 3:3:18;
txcap = mean(capacitor_value(idx,1:count),2);
 
% fprintf('TX caps: %3.3f pf\n',txcap);
% fprintf('RX caps: %3.3f pf\n',rxcap);
% fprintf('RF caps: %3.3f pf\n',refcap);
% % fprintf('caps: %3.3f pf\n',mean(capacitor_values(:,1:count),2));
% fprintf('Ext caps: %3.3f pf\n',mean(ext_capacitor_values(1:3,1:count),2));

% Determine raw count
value = mean(sensorvalues,2);

for i = 1:6
    fprintf('\nSensor %d\n',i);
    fprintf('TX cap: %3.3f pf\n', mean(capacitor_value(i*3,1:count)/1000,2));
    
    fprintf('RX cap: %3.3f pf, IDAC: %d\n', mean(capacitor_value(i*3-2,1:count),2)/1000, mean(idac(i*2-1),2));
    fprintf('Sensor raw count: %3.3f\n', value(i*2-1));

    fprintf('Ref cap: %3.3f pf, IDAC: %d\n', mean(capacitor_value(i*3-1,1:count),2)/1000, mean(idac(i*2),2));
    fprintf('Reference raw count: %3.3f\n', value(i*2));

end


function myreadserialport(src, ~)
global NS NV NSNSCAP NEXTCAP  expected_rxbytes count raw data sensorvalues idac capacitor_value ext_capacitor_values value

% % show num bytes, header and tailer
% raw = read(src, src.NumBytesAvailable,"int8")';
% if length(raw) > 10,
%     [length(raw) raw(1:3)' raw(end-3:end)']
% end

% HEADER + RAW + IDAC + CAP + EXT_CAP + TAILER + 0xFF + CR + LF
    if src.NumBytesAvailable ~= expected_rxbytes
        fprintf('Skipping line with %d bytes\n',src.NumBytesAvailable);
        if (src.NumBytesAvailable > 0)
            read(src,src.NumBytesAvailable,"int8");
        end
    else
% bytes: 2 + 2*NS + NS + 4*NSNSCAP + 4*NEXTCAP + 2 + 3;        
%        h = read(src,2,"int8");
%         raw(1:NS) = read(src, NS, "int16");
%         raw(NS+1:2*NS) = read(src, NS, "int8");
%         raw(2*NS+1:2*NS+NSNSCAP) = read(src, NSNSCAP, "int32");
%         raw(2*NS+NSNSCAP+1:2*NS+NSNSCAP + NEXTCAP) = read(src, NEXTCAP, "int32");

        r1 = read(src, NS, "int16");
        r2 = read(src, NS, "int8");
        r3 = read(src, NSNSCAP, "int32");
        r4 = read(src, NEXTCAP, "int32");
        r5 = read(src, 3, "int8");

        if count < NV,
            count = count + 1;
            count
        else
%            data(:,1:NV-1) = data(:,2:NV);
            sensorvalues(:,1:NV-1) = sensorvalues(:,2:NV);
            idac(:,1:NV-1) = idac(:,2:NV);
            capacitor_value(:,1:NV-1) = capacitor_value(:,2:NV);
            ext_capacitor_values(:,1:NV-1) = ext_capacitor_values(:,2:NV);
        end
        if (count >= 10)
            value = mean(sensorvalues(:,count-9:count),2);
        end
%        data(:,count) = raw;       
        sensorvalues(:,count) = r1;
        idac(:,count) = r2;
        capacitor_value(:,count) = r3;
        ext_capacitor_values(:,count) = r4;
    end
end

function myplot6x4(o, e)
global sensorvalues value count NV capacitor_value ext_capacitor_values plottype mode

%if plottype == 'sensor'
if mode == 1
    figure(1);
    for i = 1:6,
        for j = 1:2,
            k = (i-1)*2+j;
            subplot(6,2,k);plot(sensorvalues(k,:));
            if j == 1,
                str = sprintf('Sensor %d at %3.3f', i, value(k));
            else
                str = sprintf('Sensor Reference %d at %3.3f', i, value(k));
            end
            title(str);
            axis([1,NV,0,20e3]);
        end
    end
end

% if plottype == 'sensor_cap'
if mode == 2
    figure(1);

    for i = 1:6,
        idx = i*3-2;
        mv = max(max(capacitor_value(idx:idx+2,:)));
        subplot(6,3,i*3-2);plot(capacitor_value(i*3-2,:));grid on;
        axis([1,NV,0,mv]);
        m = mean(capacitor_value(i*3-2,count-9:count), 2)/1000;
        title(sprintf('Sensor %d, C = %3.3f pf', i, m));

        subplot(6,3,i*3-1);plot(capacitor_value(i*3-1,:));grid on;
        axis([1,NV,0,mv]);
        m = mean(capacitor_value(i*3-1,count-9:count), 2)/1000;
        title(sprintf('Ref %d, C = %3.3f pf', i, m));

        subplot(6,3,i*3);plot(capacitor_value(i*3,:));grid on;
        axis([1,NV,0,mv]);
        m = mean(capacitor_value(i*3,count-9:count), 2)/1000;
        title(sprintf('TX %d, C = %3.3f pf', i, m));
    end
end 
if mode == 3
    figure(2);
    i = 4; 
    k = (i-1)*2+1;

    % fc = 2; 
    % fs = 5; 
    % 
    % [b, a] = butter(2, fc/(fs/2)); 
    % 
    % filtered_sig = filtfilt(b, a, sensorvalues(k,:)); 
       
    %plot(filtered_sig); 
    plot(sensorvalues(k,:)); 
    str = sprintf('Sensor %d at %3.3f', i, value(k));
    title(str);
end

%end 
% 
%     m = max(max(capacitor_value));
%     mv = mean(capacitor_value,2);
%     for i = 1:6,
%         subplot(6,1,i);plot(capacitor_value(i,:));grid on;
% %         title(value(i));
%         title(sprintf('RX Cap: %3.3f pf',mv(i)/4/1000))
%         axis([1,NV,20e3,m]);
%     end

%     figure(2);

%     for i = 7:10,
%         subplot(4,1,i-6);plot(capacitor_value(i,:));grid on;
% %         title(value(i));
%         title(sprintf('TX Cap: %3.3f pf',mv(i)/6/1000))
%         axis([1,NV,20e3,m]);
%     end
end






clear;
clc;


%Math 
%using FK and homogeneous trans forms 

%write all the matrices, note that each joint has a matrix

%link len for vis scaled down by 80 times 
link1 = 116/80; 
link2 = 175.004/80; 
link3 = 105.004/80; 
link4 = 91.4/80; 
L = [link1 link2 link3 link4];  

%init angles for each joint 

syms theta1 theta2 theta3 theta4 real

H1 = [cos(theta1) -sin(theta1) 0 ;sin(theta1) cos(theta1) 0 ; 0 0 1]; 

H2 = [cos(theta2) -sin(theta2) link1 ;sin(theta2) cos(theta2) 0 ; 0 0 1]; 

H3 = [cos(theta3) -sin(theta3) link2 ;sin(theta3) cos(theta3) 0 ; 0 0 1]; 

H4 = [cos(theta4) -sin(theta4) link3 ;sin(theta4) cos(theta4) 0 ; 0 0 1]; 

H5 = [1 0 link4 ; 0 1 0 ; 0 0 1]; %link 4 is actually to the end effector, so it needs to be accounted

FK = H1*H2*H3*H4*H5;
%disp(FK); 
%in the FK matrix we should be able to now find the orientation phi and the 
% displacement for x and y  

dx = FK(1,3); 
dy = FK(2,3); 

eqn = [dx, dy]; 


%add constraints    
minDeg = 10;
maxDeg = 170;

%ok so the angles need to be constrained more so that the joints are
%natural
% phi1 = theta1; 
% phi2 = theta1 + theta2; 
% phi3 = theta1 + theta2 + theta3; 
% phi4 = theta1 + theta2 + theta3 + theta4; 

%so each orientation needs to be between -90 and 90 degrees 
%e.g. -90 <= phi1 <= 90 thus phi1 <= 90 and -phi1 <= 90

theta = [theta1 theta2 theta3 theta4];

phi1 = dot([1 0 0 0],theta);
phi2 =  dot([1 1 0 0], theta);
phi3 =  dot([1 1 1 0], theta);
phi4 =  dot([1 1 1 1], theta);


%now we need to make these bounds so that the new solver can understand the
%limits

A_upper = [1 0 0 0;
           1 1 0 0;
           1 1 1 0;
           1 1 1 1];

A_lower = -A_upper; 

B_upper = deg2rad(90) * ones(4,1);

A = [A_upper; A_lower]; 

B = [B_upper; B_upper]; 

%test
% theta_ok  = deg2rad([20 20 20 20])';
% theta_bad = deg2rad([50 50 50 50])';
% 
% test1 = A * theta_ok;
% test2 = A * theta_bad;
% 
% res1 = all(test1  <= B);
% res2 = all(test2 <= B);

bounds = deg2rad([
    minDeg, maxDeg;  % theta1 boundaries
    minDeg, maxDeg;  % theta2 boundaries
    minDeg, maxDeg;  % theta3 boundaries
    minDeg, maxDeg;   % theta4 boundaries
]);

%how I want the angles to line up 
objective = @(theta) sum(theta.^2);

%bounds
lb = deg2rad(-85) * ones(4,1);
ub = deg2rad(85)  * ones(4,1);

fk = @(theta) [ ...
    L(1)*cos(theta(1)) + L(2)*cos(theta(1)+theta(2)) + L(3)*cos(theta(1)+theta(2)+theta(3)) + L(4)*cos(theta(1)+theta(2)+theta(3)+theta(4)); ...
    L(1)*sin(theta(1)) + L(2)*sin(theta(1)+theta(2)) + L(3)*sin(theta(1)+theta(2)+theta(3)) + L(4)*sin(theta(1)+theta(2)+theta(3)+theta(4)) ];

options = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'sqp');

servoOffsetDeg = [170 90 90 90]';
signVec = [1 -1 -1 -1]';


%% ---- Open the Arduino connection once, kept alive across every solve ----
% Not sure which port it's on? Run: serialportlist("available")
sendToArduino = true;      % flip to true once the Arduino is plugged in and the sketch is loaded
arduinoPort   = "/dev/cu.usbmodem101";     % Arduino's port
baudRate      = 9600;     % must match Serial.begin(...) in the sketch

arduinoObj = [];
if sendToArduino
    arduinoObj = serialport(arduinoPort, baudRate);
    configureTerminator(arduinoObj, "LF");
    pause(2);   % opening the port resets most Arduinos; give it time to boot
end


%% ---- Interactive loop: type a new X/Y, get a new fmincon solve, send it ----
% seed for the first solve, re-seeded from the previous solution after
% that, which tends to help fmincon converge faster and keeps successive
% poses closer together rather than jumping between unrelated local minima
theta0 = deg2rad([90 30 0 -90])';

while true
    xIn = input('Target X (or q to quit): ', 's');
    if strcmpi(strtrim(xIn), 'q')
        break;
    end
    yIn = input('Target Y: ', 's');
    if strcmpi(strtrim(yIn), 'q')
        break;
    end

    x = str2double(xIn);
    y = str2double(yIn);
    if isnan(x) || isnan(y)
        disp('Invalid coordinates, try again.');
        continue;
    end

    target = [x; y];
    nonlcon = @(theta) deal([], fk(theta) - target);

    thetaSol = fmincon(objective, theta0, A, B, [], [], lb, ub, nonlcon, options);

    disp('Solved joint angles (degrees):');
    disp(rad2deg(thetaSol));

    theta0 = thetaSol;   % seed the next solve from here

    if ~isempty(arduinoObj) && isvalid(arduinoObj)
        convertedAngle = rad2deg(thetaSol) .* signVec;
        rawCmdDeg = servoOffsetDeg - convertedAngle;
        cmdStr = sprintf('%.1d,%.1d,%.1d,%.1d', rawCmdDeg(1), rawCmdDeg(2), rawCmdDeg(3), rawCmdDeg(4));
        writeline(arduinoObj, cmdStr);

        pause(0.2);   % give the Arduino a moment to respond
        for i = 1:10
            lineData = readline(arduinoObj);
            disp(lineData);
            if strcmp(lineData, "OK")
                break;
            end
        end
    end
end

if ~isempty(arduinoObj) && isvalid(arduinoObj)
    delete(arduinoObj);
end

disp('Connection closed.');
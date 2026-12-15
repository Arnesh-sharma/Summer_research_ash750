% Plotting all the sensors on the same bode plot
figure; 
hold on; 
myColours = hsv(25);
for i = 0:5
        filename = sprintf('SEN%d5V.csv', i);

        if isfile(filename)
            data = readmatrix(filename); 
            
            freq = data(:, 2); 
            mag = data(:, 3); 

            %plotting time baby!!!
            %so essentially whats happening here is that when a file is
            %read and the plot is made and all that the actual data is
            %taken into account, eg if sensore 33 has been plotted so when
            %the user clicks on it in the plot it prints that the data
            %corresponds to sensor 33 this is done with User Data part. The
            %clicking part is done by the button down part which says hey
            %when the user has clicked the line do something and in this
            %case it displays the filename/userdata. 
     
            h = semilogx(freq, mag, 'LineWidth',1.5);
            h.UserData = sprintf('%d (File = %s)', i, filename);
            h.ButtonDownFcn = @(src, event) disp(src.UserData); 
            grid on; 
            hold on; 
        else
            printf('File %s not found/there is an error... So skipping that fella\n', filename) 
        end 
   end  

%labels 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude (dB)'); 
title('Bode plot of all JFET V6 sensors')
legend('sen0','sen1', 'sen2', 'sen3', 'sen4', 'sen5'); 
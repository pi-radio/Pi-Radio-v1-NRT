%% DEMO: Basic Tx/Rx to test the RFSoC board and the Pi-Radio v1 SDR

% Packages
% Add the folder containing +piradio to the MATLAB path.
addpath('../../');

% Parameters
isDebug = true;		% print debug messages

% Create two Fully Digital SDRs (sdr0 and sdr1)
sdr0 = piradio.sdr.FullyDigital('ip', "10.1.1.43", 'isDebug', isDebug, ...
    'figNum', 101, 'name', 'revB-0007');

%sdr1 = piradio.sdr.FullyDigital('ip', "10.1.1.51", 'isDebug', isDebug, ...
%    'figNum', 101, 'name', 'revB-0001');

% Configure the RFSoC
sdr0.fpga.configure('../../config/rfsoc.cfg');
%sdr1.fpga.configure('../../config/rfsoc.cfg');

% Make sure that the nodes are silent (not transmitting)
nFFT = 1024;
txtd = zeros(nFFT, sdr0.nch);
sdr0.send(txtd);
%sdr1.send(txtd);

%% Decide which is the TX and which is the RX
sdrTX = sdr0;
%sdrRX = sdr1;

%% Create time-domain samples and send them to the DACs
clc;
nFFT = 1024;	% number of samples to generate for each DAC
scMin = 420;
scMax = 420;
constellation = [1+1j 1-1j -1+1j -1-1j];

% Initialize the TX data. Each TX channel sends a different tone
txtd = zeros(nFFT, sdr0.nch);
for ich = 1:4
	txfd = zeros(nFFT,1);
    for sc = scMin:scMax
        if sc == 0
            continue;
        end
   	    txfd(nFFT/2 + 1 + sc) = constellation(randi(4));
    end
	txfd = fftshift(txfd);
	txtd(:,ich) = ifft(txfd);
end

txtd = txtd./max(real(txtd))*30000*1;

% Send the data to the DACs
sdr0.send(txtd);

%% Receive data from the ADCs

% To read data from the ADCs we use the `recv` method of the FullyDigital
% sdr class. This method has 3 arguments. 
% *  nsamp: number of continuous samples to read per channel
% *  nskip: number of samples to skip
% * nbatch: number of batches

nFFT = 1024;	% num of FFT points
nskip = 1024;	% skip ADC data for 1024 cc
ntimes = 200;	% num of batches

% Finally, call the `recv` method
rxtd = sdr0.recv(nFFT, nskip, ntimes);

%% Bullshit testing
nread = 1024;
nskip = 1024;
nbatch = 10;
blob = sdr0.recvADC(nread, nskip, nbatch);

figure(101); clf;
for i=1:8
    subplot(4,2,i);
    d = blob(:, 10, i);
    plot(d);
    ylim([-3000 3000]);
end

a = blob(:, 10, 7);
b = blob(:, 10, 8);
c = a + 1j*b;
d = fftshift(fft(c));
figure(1);
plot(mag2db(abs(d)));

%% Close the TCP Connections and clear the Workspace variables
clear sdr0 sdr1;
clear sdrTX sdrRX;
clear ans fs iadc idac ip isDebug itimes mem nadc ndac nFFT nbatch nsamp;
clear nskip ntimes rxtd scs scToUse txfd txtd nch ich;
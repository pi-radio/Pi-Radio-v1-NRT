
%% Bullshit testing
clc;
nread = 1024;
nskip = 1024;
nbatch = 10;
blob = sdr0.recvADC(nread, nskip, nbatch);

figure(1); clf;
for i=7:8
    subplot(1,2,i-6);
    d = blob(:, 10, i);
    plot(d);
    ylim([-3000 3000]);
end

a = blob(:, 10, 7);
b = blob(:, 10, 8);

%a = a ./ mean(abs(a));
%b = b ./ mean(abs(b));

c = a + 1j*b;
d = fftshift(fft(c));
[val, ind] = max(mag2db(abs(d)));
sc = ind - nFFT/2 - 1
figure(1); clf;
subplot(2,2,1);
plot(mag2db(abs(d)));
ylim([50 150]);
xlim([1 1024]);
grid on;
clear c;

% Generate Complex sinusoid #1 from 'a'
c = hilbert(a);
if sc > 0
    re = real(c);
    im = imag(c);
else
    re = real(c);
    im = -imag(c);
end
subplot(2,2,2);
plot(re, '.-'); hold on;
plot(im, '*-'); hold off;
x1 = re + 1j*im;
clear c re im;

% Generate Complex sinusoid #2 from 'b'
c = hilbert(b);
if sc > 0
    im = real(c);
    re = -1*imag(c);
else
    im = real(c);
    re = imag(c);
end
subplot(2,2,3);
plot(re, '.-'); hold on;
plot(im, '*-'); hold off;
x2 = re + 1j*im;
clear c re im;

x1_fd = fft(x1);
x2_fd = fft(x2);
corr_fd = x1 .* conj(x2);
corr_td = ifft(corr_fd);
corr_td = fftshift(corr_td); % Move the peak to the center
subplot(2,2,4);
plot(mag2db(abs(corr_td)));
ylim([50 150]);
[val, ind] = max(mag2db(abs(corr_td)));

phase_error = rad2deg(angle(corr_td(ind)))

mag_error = mag2db(rms(a)) - mag2db(rms(b))

desired_sb = mag2db(abs(d(nFFT/2 + 1 + sc)));
undesired_sb = mag2db(abs(d(nFFT/2 + 1 - sc)));
sb_suppression = desired_sb - undesired_sb

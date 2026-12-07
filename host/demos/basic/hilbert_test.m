clear; clc;
sc = 2;
nFFT = 1024;
tx_fd = zeros(nFFT, 1);
tx_fd(nFFT/2 + 1 + sc) = 1;
tx_fd = fftshift(tx_fd);

% Recover the complex sine from cos only
tx_td = ifft(tx_fd);
tx_td = real(tx_td);
subplot(1,2,1);
a = hilbert(tx_td);
if sc > 0
    re = real(a);
    im = imag(a);
else
    re = real(a);
    im = -imag(a);
end
plot(re, '-'); hold on;
plot(im, '*'); hold off;

% Recover the complex sine from sin only
tx_td = ifft(tx_fd);
tx_td = imag(tx_td);
a = hilbert(tx_td);
if sc > 0
    im = real(a);
    re = -1*imag(a);
else
    im = real(a);
    re = imag(a);
end
subplot(1,2,2);
plot(re, '-'); hold on;
plot(im, '*'); hold off;

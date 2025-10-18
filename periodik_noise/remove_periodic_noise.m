function [clean_img, notch_points, H] = remove_periodic_noise(img)
% Automatic periodic-noise removal (grayscale)
% Works for any image size; avoids size-mismatch errors.

f = im2double(img);
if size(f,3) > 1
    f = rgb2gray(f);
end
[M,N] = size(f);

F = fftshift(fft2(f));
S = log(1 + abs(F));

% remove DC center
cx = floor(N/2)+1;  cy = floor(M/2)+1;
r = 5;
S(max(1,cy-r):min(M,cy+r), max(1,cx-r):min(N,cx+r)) = 0;

% detect bright peaks
th = mean(S(:)) + 2.5*std(S(:));
peaks = bwareaopen(S > th, 5);
[v,u] = find(peaks);
notch_points = [u - cx, v - cy];

% build notch filter (all arrays forced to M×N)
D0 = 8;
[uGrid,vGrid] = meshgrid( (-floor(N/2)):(ceil(N/2)-1), ...
                          (-floor(M/2)):(ceil(M/2)-1) );
H = ones(M, N);

for k = 1:size(notch_points,1)
    u0 = notch_points(k,1);
    v0 = notch_points(k,2);

    Dk  = sqrt((uGrid - u0).^2 + (vGrid - v0).^2);
    Dk2 = sqrt((uGrid + u0).^2 + (vGrid + v0).^2);

    % Gaussian notches that gently suppress only near the detected frequencies
    notch_strength = 1.0;  % full suppression
    notch = 1 - notch_strength * exp(-(Dk.^2)/(2*(D0^2))) .* exp(-(Dk2.^2)/(2*(D0^2)));
    % Combine by multiplying
    H = H .* notch;
end


G = F .* H;
clean_img = mat2gray(real(ifft2(ifftshift(G))));

% optional display
figure('Name','Periodic Noise Removal');
subplot(2,2,1); imshow(f,[]); title('Original');
subplot(2,2,2); imshow(S,[]); title('Fourier Spectrum');
subplot(2,2,3); imshow(peaks,[]); title('Detected Peaks');
subplot(2,2,4); imshow(clean_img,[]); title('Filtered');
fprintf('Detected %d notch points\n', size(notch_points,1));
end

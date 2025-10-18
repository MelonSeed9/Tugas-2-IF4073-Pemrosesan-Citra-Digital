function out = frequency_highpass(img, D0, type)
    % FREQUENCY_HIGHPASS - Apply an ideal, Gaussian, or Butterworth high-pass filter
    % in the frequency domain (grayscale image version).

    % --- Convert to grayscale double
    f = im2double(rgb2gray(img));
    [M, N] = size(f);

    % --- Correct frequency grid (M×N)
    [u, v] = meshgrid(-floor(N/2):ceil(N/2)-1, ...
                      -floor(M/2):ceil(M/2)-1);
    D = sqrt(u.^2 + v.^2);

    % --- Build the filter mask
    switch lower(type)
        case 'ideal'
            H = double(D > D0);
        case 'gaussian'
            H = 1 - exp(-(D.^2) / (2 * (D0^2)));
        case 'butterworth'
            n = 2;
            H = 1 ./ (1 + (D0 ./ (D + eps)).^(2 * n));
        otherwise
            error('Unknown filter type');
    end

    % --- Apply the filter
    F = fftshift(fft2(f));
    G = F .* H;

    % --- Inverse FFT
    out = mat2gray(real(ifft2(ifftshift(G))));
end

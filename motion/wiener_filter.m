function restored = wiener_filter(img_blur, PSF, K)
    if nargin < 3
    K = 0.01;
    end

    B = im2double(img_blur);
    [M, N, C] = size(B);

    % Build OTF (frequency response) by padding PSF into image-size and fft2
    Hpad = zeros(M, N);
    [hM, hN] = size(PSF);
    r0 = 1 + floor((M - hM)/2);
    c0 = 1 + floor((N - hN)/2);
    Hpad(r0:r0+hM-1, c0:c0+hN-1) = PSF;
    H = fft2(ifftshift(Hpad));   % OTF in frequency domain

    % Prepare denominator: |H|^2 + K
    H_abs2 = abs(H).^2;
    den = H_abs2 + K;

    restored = zeros(size(B));
    for ch = 1:C
        G = fft2(B(:,:,ch));
        % Wiener formula: F_hat = (H* / (|H|^2 + K)) .* G
        F_hat = (conj(H) ./ den) .* G;
        f_hat = real(ifft2(F_hat));
        restored(:,:,ch) = f_hat;
    end

    % Normalize to [0,1]
    restored = mat2gray(restored);
end

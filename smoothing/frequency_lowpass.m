function out = frequency_lowpass(img, D0, type)
    f = im2double(rgb2gray(img));
    [M, N] = size(f);
    [u, v] = meshgrid(-floor(N/2):floor(N/2)-1, -floor(M/2):floor(M/2)-1);
    D = sqrt(u.^2 + v.^2);
    switch lower(type)
        case 'ideal'
            H = double(D <= D0);
        case 'gaussian'
            H = exp(-(D.^2)/(2*(D0^2)));
        case 'butterworth'
            n = 2;
            H = 1 ./ (1 + (D./D0).^(2*n));
        otherwise
            error('Unknown filter type');
    end
    F = fftshift(fft2(f));
    G = F .* H;
    out = real(ifft2(ifftshift(G)));
end

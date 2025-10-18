function out = brighten_frequency(img, alpha)
    % brighten_frequency - Brighten an image in the frequency domain
    % img: input image (grayscale or RGB)
    % alpha: power factor (<1 brightens, >1 darkens)

    % Convert image to double
    img = im2double(img);

    % If grayscale
    if size(img, 3) == 1
        out = process_channel(img, alpha);
    else
        % If RGB, process each color channel separately
        out = zeros(size(img));
        for c = 1:3
            out(:,:,c) = process_channel(img(:,:,c), alpha);
        end
    end

    out = mat2gray(out);
end


function result = process_channel(channel, alpha)
    F = fftshift(fft2(channel));
    magnitude = abs(F);
    phase = angle(F);
    boosted = magnitude.^alpha;          % alpha < 1 brightens, >1 darkens
    F_new = boosted .* exp(1i*phase);
    result = real(ifft2(ifftshift(F_new)));
end

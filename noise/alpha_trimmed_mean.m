function out = alpha_trimmed_mean(img, n, d)
    % d = total number of pixels trimmed (e.g. d=2 means remove 1 min & 1 max)
    img = im2double(img);
    pad = floor(n/2);
    [M,N,Ch] = size(img);
    out = zeros(size(img));

    trim = floor(d/2);
    for c = 1:Ch
        f = padarray(img(:,:,c), [pad pad], 'replicate');
        for i = 1:M
            for j = 1:N
                window = f(i:i+n-1, j:j+n-1);
                sorted = sort(window(:));
                sorted = sorted(trim+1:end-trim);
                out(i,j,c) = mean(sorted);
            end
        end
    end
end

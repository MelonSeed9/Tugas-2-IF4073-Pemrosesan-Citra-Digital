function out = midpoint_filter(img, n)
    img = im2double(img);
    pad = floor(n/2);
    [M,N,Ch] = size(img);
    out = zeros(size(img));

    for c = 1:Ch
        f = padarray(img(:,:,c), [pad pad], 'replicate');
        for i = 1:M
            for j = 1:N
                window = f(i:i+n-1, j:j+n-1);
                out(i,j,c) = (min(window(:)) + max(window(:))) / 2;
            end
        end
    end
end

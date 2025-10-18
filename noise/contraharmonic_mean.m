function out = contraharmonic_mean(img, n, Q)
    img = im2double(img);
    pad = floor(n/2);
    [M,N,Ch] = size(img);
    out = zeros(size(img));

    for c = 1:Ch
        f = padarray(img(:,:,c), [pad pad], 'replicate');
        for i = 1:M
            for j = 1:N
                window = f(i:i+n-1, j:j+n-1);
                num = sum(window(:).^(Q+1));
                den = sum(window(:).^Q) + eps;
                out(i,j,c) = num / den;
            end
        end
    end
end

function g = myConv2D(f, h)
    % f : input image 
    % h : mask 
    % g : output image

    if size(f,3) == 3
        g = zeros(size(f));
        for c = 1:3
            g(:,:,c) = myConv2D(f(:,:,c), h);
        end
        g = uint8(g);
        return;
    end

    f = double(f);
    [M, N] = size(f);
    [m, n] = size(h);
    padM = floor(m/2);
    padN = floor(n/2);
    fpad = padarray(f, [padM padN], 'replicate');
    h = rot90(h, 2);

    g = zeros(M, N);
    for i = 1:M
        for j = 1:N
            region = fpad(i:i+m-1, j:j+n-1);
            g(i,j) = sum(sum(region .* h));
        end
    end
    g = uint8(mat2gray(g)*255);
end

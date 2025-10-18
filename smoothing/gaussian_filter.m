function out = gaussian_filter(img, n, sigma)
    [x, y] = meshgrid(-floor(n/2):floor(n/2));
    h = exp(-(x.^2 + y.^2)/(2*sigma^2));
    h = h / sum(h(:));
    out = myConv2D(img, h);
end

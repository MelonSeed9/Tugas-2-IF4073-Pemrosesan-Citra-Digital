function out = mean_filter(img, n)
    h = ones(n)/(n^2);
    out = myConv2D(img, h);
end

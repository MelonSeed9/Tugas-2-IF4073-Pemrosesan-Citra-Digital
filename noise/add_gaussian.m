function noisy = add_gaussian(img, mean, var)
    noisy = imnoise(img, 'gaussian', mean, var);
end

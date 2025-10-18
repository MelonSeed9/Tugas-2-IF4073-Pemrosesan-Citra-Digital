function noisy = add_saltpepper(img, density)
    noisy = imnoise(img, 'salt & pepper', density);
end

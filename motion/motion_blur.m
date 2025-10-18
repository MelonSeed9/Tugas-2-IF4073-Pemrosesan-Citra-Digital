function blurred = motion_blur(img, len, theta)
    PSF = fspecial('motion', len, theta);
    blurred = imfilter(img, PSF, 'conv', 'circular');
end

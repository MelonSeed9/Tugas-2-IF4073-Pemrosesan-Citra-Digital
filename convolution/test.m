img = imread("C:\Andi\7\PCD\tugas2\test\butterfly.png");
mask = gaussian_mask(5, 1.0);
result = myConv2D(img, mask);
imshowpair(result, imfilter(img, mask), 'montage');
title('Custom vs MATLAB imfilter');

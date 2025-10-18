function out = arithmetic_mean(img, n)
    img = im2double(img);
    kernel = ones(n)/(n^2);

    if size(img,3) == 1
        out = conv2(img, kernel, 'same');
    else
        out = zeros(size(img));
        for c = 1:3
            out(:,:,c) = conv2(img(:,:,c), kernel, 'same');
        end
    end
end

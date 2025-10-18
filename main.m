function main
    addpath(genpath(pwd));

    close all;
    fig = figure('Name','Tugas 2 - Pemrosesan Citra Digital',...
                 'NumberTitle','off',...
                 'Position',[200 100 1100 700],...
                 'Color',[0.95 0.95 0.95]);

    % --- Panels
    panelWidth = 240;
    uipanel('Parent',fig,'Title','Menu','FontSize',11,...
            'ForegroundColor',[0 0 0],...
            'Position',[0.02 0.05 panelWidth/1100 0.9]);

    ax = axes('Parent',fig,'Units','normalized',...
              'Position',[0.3 0.15 0.65 0.7]);
    title(ax, 'Image Preview', 'Color', [0 0 0]);

    % --- Shared app data
    handles.img = [];
    guidata(fig, handles);

    % --- Buttons
    y0 = 0.8; dy = 0.08;
    makeBtn(fig, 'Load Image',     @(~,~)load_image(fig), 0.03, y0);
    makeBtn(fig, '1. Custom Convolution', @(~,~)run_convolution(fig), 0.03, y0-1*dy);
    makeBtn(fig, '2. Smoothing / Blurring', @(~,~)run_smoothing(fig), 0.03, y0-2*dy);
    makeBtn(fig, '3. High-Pass Filter', @(~,~)run_highpass(fig), 0.03, y0-3*dy);
    makeBtn(fig, '4. Brightening', @(~,~)run_brighten(fig), 0.03, y0-4*dy);
    makeBtn(fig, '5. Noise & Removal', @(~,~)run_noise(fig), 0.03, y0-5*dy);
    makeBtn(fig, '6. Periodic Noise', @(~,~)run_periodic(fig), 0.03, y0-6*dy);
    makeBtn(fig, '7. Motion & Wiener', @(~,~)run_motion(fig), 0.03, y0-7*dy);
    makeBtn(fig, 'Original Image', @(~,~)original_image(fig), 0.03, y0-8*dy);
    makeBtn(fig, 'Exit', @(~,~)close(fig), 0.03, y0-9*dy);
end

function makeBtn(fig, label, callback, x, y)
    uicontrol('Parent',fig,'Style','pushbutton','String',label,...
              'Units','normalized','Position',[x y 0.2 0.06],...
              'BackgroundColor',[0.85 0.9 0.95],...
              'ForegroundColor',[0 0 0],...         
              'FontWeight','bold',...
              'FontSize',10,'Callback',callback);
end

function makeChoice(fig, label, options, callback, x, y)
    uicontrol('Parent',fig,'Style','text','String',label,...
              'Units','normalized','Position',[x y+0.05 0.2 0.03],...
              'BackgroundColor',[0.95 0.95 0.95],...
              'ForegroundColor',[0 0 0],...
              'FontSize',10,...
              'Tag','filterLabel');
    uicontrol('Parent',fig,'Style','popupmenu',...
          'String',options,...
          'Units','normalized','Position',[x y 0.2 0.05],...
          'BackgroundColor',[1 1 1],...
          'Tag','filterChoice',...
          'FontSize',10,'Callback',callback);
end
%% --- Show Original Image
function original_image(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    axes(findobj(fig,'Type','axes'));
    imshow(handles.img);
    title('Original Image', 'Color', [0 0 0]);
end

%% --- Load Image
function load_image(fig)
    [file, path] = uigetfile({'*.jpeg;*.jpg;*.png;*.tif','Image Files'});
    if isequal(file,0)
        return;
    end
    img = imread(fullfile(path,file));
    handles = guidata(fig);
    handles.img = img;
    guidata(fig, handles);
    axes(findobj(fig,'Type','axes'));
    imshow(img);
    title('Original Image');
end

%% --- Task 1: Convolution
function run_convolution(fig)
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    mask = gaussian_mask(7, 1.0);
    result = myConv2D(handles.img, mask);
    result2 = imfilter(handles.img, mask, 'same');
    axes(findobj(fig,'Type','axes'));
    montage({handles.img, result, result2}, 'Size', [1 3]);
    title('Original | custom conv2| Matlab imfilter', 'Color', [0 0 0]);
end

%% --- Task 2: Smoothing
function run_smoothing(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));

    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    makeChoice(fig, 'Smoothing Filter:', ...
            {'Mean Filter','Gaussian Filter','Frequency LPF'}, ...
            @filterChoiceCallback, 0.1, 0.62);
end

function filterChoiceCallback(src, ~)
    fig = ancestor(src, 'figure');
    choice = src.Value;
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    switch choice
        case 1 % Mean Filter
            result = mean_filter(handles.img, 5);
            titleText = 'Mean Filter Result';
        case 2 % Gaussian Filter
            result = gaussian_filter(handles.img, 5, 1.0);
            titleText = 'Gaussian Filter Result';
        case 3 % Frequency Low-Pass Filter
            result1 = frequency_lowpass(handles.img, 40, 'gaussian');
            result2 = frequency_lowpass(handles.img, 40, 'ideal');
            result3 = frequency_lowpass(handles.img, 40, 'butterworth');
            montage({result1, result2, result3}, 'Size', [1 3]);
            titleText = 'Frequency Low-Pass Filter Result (1: Gaussian, 2: Ideal, 3: Butterworth)';
            title(titleText, 'Color', [0 0 0]);
            return;
        otherwise
            return;
    end

    axes(findobj(fig,'Type','axes'));
    imshow(result);
    title(titleText, 'Color', [0 0 0]);

end

%% --- Task 3: High-Pass
function run_highpass(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));


    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    
    out1 = frequency_highpass(handles.img, 40, 'ideal');
    out2 = frequency_highpass(handles.img, 40, 'gaussian');
    out3 = frequency_highpass(handles.img, 40, 'butterworth');

    figure;
    subplot(2,2,1); imshow(handles.img, []); title('Original');
    subplot(2,2,2); imshow(out1, []); title('Ideal HPF');
    subplot(2,2,3); imshow(out2, []); title('Gaussian HPF');
    subplot(2,2,4); imshow(out3, []); title('Butterworth HPF');
end


%% --- Task 4: Brightening
function run_brighten(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    result = brighten_frequency(handles.img, 1.1);
    axes(findobj(fig,'Type','axes'));
    imshowpair(handles.img, result, 'montage');
    title('Original and Brightened Image', 'Color', [0 0 0]);
end

%% --- Task 5: Noise Addition and Removal
function run_noise(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end

    makeChoice(fig, 'Noise Removal Filter:', ...
            {'Arithmetic Mean','Geometric Mean','Harmonic Mean',...
             'Min Filter','Max Filter','Median Filter', 'Alpha Trimmed Mean',...
             'Contraharmonic Mean', 'Midpoint Filter'}, ...
            @noiseChoiceCallback, 0.1, 0.38);
end

function noiseChoiceCallback(src, ~)
    fig = ancestor(src, 'figure');
    choice = src.Value;
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    noisy1 = imnoise(im2double(handles.img), 'salt & pepper', 0.05);
    noisy2 = imnoise(im2double(handles.img), 'gaussian', 0, 0.01);
    switch choice
        case 1 % Arithmetic Mean
            result = arithmetic_mean(noisy1, 5);
            result2 = arithmetic_mean(noisy2, 5);
            titleText = 'Arithmetic Mean Filter Result';
        case 2 % Geometric Mean
            result = geometric_mean(noisy1, 5);
            result2 = geometric_mean(noisy2, 5);
            titleText = 'Geometric Mean Filter Result';
        case 3 % Harmonic Mean
            result = harmonic_mean(noisy1, 5);
            result2 = harmonic_mean(noisy2, 5);
            titleText = 'Harmonic Mean Filter Result';
        case 4 % Min Filter
            result = min_filter(noisy1, 5);
            result2 = min_filter(noisy2, 5);
            titleText = 'Min Filter Result';
        case 5 % Max Filter
            result = max_filter(noisy1, 5);
            result2 = max_filter(noisy2, 5);
            titleText = 'Max Filter Result';
        case 6 % Median Filter
            result = median_filter(noisy1, 5);
            result2 = median_filter(noisy2, 5);
            titleText = 'Median Filter Result';
        case 7 % Alpha Trimmed Mean
            result = alpha_trimmed_mean(noisy2, 5, 4);
            result2 = alpha_trimmed_mean(noisy2, 5, 4);
            titleText = 'Alpha Trimmed Mean Filter Result';
        case 8 % Contraharmonic Mean
            result = contraharmonic_mean(noisy2, 5, 1.5);
            result2 = contraharmonic_mean(noisy2, 5, -1.5);
            titleText = 'Contraharmonic Mean Filter Result';
        case 9 % Midpoint Filter
            result = midpoint_filter(noisy1, 5);
            result2 = midpoint_filter(noisy2, 5);
            titleText = 'Midpoint Filter Result';
        otherwise
            return;
    end

    axes(findobj(fig,'Type','axes'));
    figure;
    subplot(2,2,1); imshow(noisy1); title('Salt & Pepper Noise');
    subplot(2,2,2); imshow(result); title(titleText);
    subplot(2,2,3); imshow(noisy2); title('Gaussian Noise');
    subplot(2,2,4); imshow(result2); title(titleText);
end

%% --- Task 6: Periodic Noise Removal
function run_periodic(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end

    [clean_img, ~, ~] = remove_periodic_noise(handles.img);

    axes(findobj(fig,'Type','axes'));
    imshow(clean_img);
    title('Cleaned Image', 'Color', [0 0 0]);
end

%% --- Task 7: Motion Blur & Wiener
function run_motion(fig)
    delete(findobj(fig, 'Tag', 'filterChoice'));
    delete(findobj(fig, 'Tag', 'filterLabel'));
    handles = guidata(fig);
    if isempty(handles.img), errordlg('Load image first!'); return; end
    PSF = fspecial('motion', 15, 45);
    blur = imfilter(handles.img, PSF, 'conv', 'circular');
    result = wiener_filter(blur, PSF, 0.00003);
    axes(findobj(fig,'Type','axes'));
    imshowpair(blur, result, 'montage');
    title('Blurred (left) vs Wiener Restored (right)', 'Color', [0 0 0]);
end

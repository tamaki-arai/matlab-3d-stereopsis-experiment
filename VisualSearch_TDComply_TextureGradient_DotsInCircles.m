%% Screen Settings
Screen('Preference', 'SkipSyncTests', 1);
% Arguments:
% - 'Preference'     : Command to set a global Psychtoolbox preference
% - 'SkipSyncTests'  : Name of the specific preference (skip vertical-sync timing test)
% - 1                : Enable skipping (0 = do not skip, 1 = skip)
% Returns: 
% - none (this function sets a global preference in Psychtoolbox)
% Purpose:
% - Allows the window to open even if the sync tests fail; useful for debugging
%   but may reduce stimulus timing accuracy


% --- Open Window ---
PsychImaging('PrepareConfiguration');
% Arguments:
% - 'PrepareConfiguration' : Initializes the PsychImaging pipeline configuration.
% Returns:
% - none (prepares internal structures for later configuration and window setup)
% Purpose:
% - Sets up Psychtoolbox’s imaging pipeline system so that additional imaging
%   tasks (e.g., stereo rendering, color correction, shaders) can be added
%   before opening a window.

PsychImaging('AddTask', 'General', 'InterleavedLineStereo', 0);
% Arguments:
% - 'AddTask'              : Adds a processing or display task to the imaging pipeline.
% - 'General'              : Specifies the general category of the task (applies to the full pipeline).
% - 'InterleavedLineStereo': Enables interleaved-line stereo display mode,
%                            where alternating horizontal lines are sent to left/right eyes.
% - 0                      : Optional argument (here, 0 = disable stereo sync or use default setting).
% Returns:
% - none (registers the stereo display task internally)
% Purpose:
% - Configures the display pipeline to use an interleaved-line stereo format,
%   required for displays or glasses that separate left/right views by line.


% --- Displays ---
% Stimuli Display
[windowPtr_stimuli, winRect_stimuli] = PsychImaging('OpenWindow', 1, 0, [], [], [], 100);
% Arguments:
% - 'OpenWindow' : Opens a new onscreen window using the prepared imaging pipeline.
% - 2            : Screen number (0 = main display, 1 = external display in Windows / 1 = main display, 2 = external display in MacOS).
% - 0            : Background color (here, black [RGB 0 0 0]).
% - []           : Window rectangle (empty = full screen).
% - []           : Bits per color component (default system setting).
% - []           : Stereomode (default; overridden by AddTask if needed).
% - 100          : Multisample anti-aliasing level (here, 100 samples per pixel; optional).
% Returns:
% - windowPtr : Pointer (handle) to the opened onscreen window.
% - winRect   : Rectangle [left top right bottom] describing the window’s size and position.
% Purpose:
% - Creates and opens a window for stimulus presentation using the configured
%   imaging pipeline and stereo mode.

% Response Display
[windowPtr_response, winRect_response] = Screen('OpenWindow', 2, [0, 0, 0]);
% Arguments:
% - 'OpenWindow' : Opens a new onscreen window (standard, non-imaging mode).
% - 1            : Screen number (0 = main display, 1 = external display in Windows / 
%                  1 = main display, 2 = external display in macOS).
% - [0 0 0]      : Background color in RGB (here, black).
% Returns:
% - windowPtr_response : Pointer (handle) to the opened onscreen window for response tasks.
% - winRect_response   : Rectangle [left top right bottom] describing the window size/position.
% Purpose:
% - Creates a separate window used for response collection or feedback display.

disp('All windows opened.');



%% Constants
% --- General ---
CENTIMETER_PER_PIXEL = 0.0265; % Pixel pitch; pixel pitch of MITSUBISHI RDT233WX-3D(BK): 0.0265[cm/px]
THETA_V_ALL = [-60, -30, 0, 30, 60]; % To be set to [-60, -30, 0, 30, 60]; [°]; later converted into [rad]
REPETITION_OF_ONE_COMBINATION = 5; % To be set to 5
DEPTH_PERCEPTION_TIMES = 5; % To be set to 5
ALLOWED_KEYS = {'9', '7', '1', '3'}; % For external keyboard; this order of the keys on the external keyboard is the same as that of quadrants;
TIMEUP = 20; % To be set to 20; [s]; One visual search is halted after this time 


% --- Loading Messages ---
LOADING_MESSAGES = {
    'Did you know that honey never spoils? Archaeologists have found perfectly\n edible honey in ancient Egyptian tombs that''s over 3,000 years old.';
    'Bananas are berries, but strawberries aren''t. Botanically, bananas qualify\n as berries, while strawberries do not because their seeds are on the outside.';
    'The Eiffel Tower can grow over 15 cm taller in summer.\n Heat expands the metal, making the structure temporarily taller on hot days.';
    'Did you know octopuses have three hearts—two pump blood to the gills,\n and one pumps it to the rest of the body?';
    'A day on Venus is longer than a year on Venus,\n because it rotates extremely slowly on its axis.';
    'The shortest U.S. presidential term belonged to William Henry Harrison,\nwho died of pneumonia after serving only\n 31 days in office in 1841.\nThis made him the first president to die in office.';
    'Mount Everest grows taller by a tiny amount each year.\nThis is because the Indian and Eurasian tectonic plates continue \nto collide, pushing the peak higher.';
    'Wombats are the only animal known to produce cube-shaped feces.\nScientists believe this unique shape helps prevent their droppings from\n rolling off the rocks and logs where they use them to mark territory.';
    'The ancient Greek philosopher Plato is credited with creating one of\n the earliest known alarm clocks. It used a system of water\n that would eventually fill a chamber and trigger\n a loud whistle at a set time.';
    'The Arctic Ocean is the smallest and shallowest of the world''s five \nmajor oceans. It is also the least salty and is mostly covered \nby sea ice for much of the year.';
    'Sound travels nearly five times faster in water than it does in air.\nThis is because water molecules are packed much closer together,\nallowing vibrations to transfer more quickly.';
    'Mars is known as the "Red Planet" because its surface is covered \nin large amounts of iron oxide, commonly known as rust.\nThis rusted dust is kicked up into the atmosphere,\ngiving the planet its reddish-orange appearance.';
    'The symbol for the British currency, £(the pound sign), is derived \nfrom the letter ''L'', which stands for libra. This was an ancient \nRoman unit of weight used for money.';
    'Vehicle tires are naturally white, as natural rubber is milky-white.\nCarbon black is added during manufacturing to increase durability,\nstrength, and longevity, which gives them their iconic black color.';
    'A group of flamingos is called a flamboyance.';
    'The shortest war in history was between Britain and Zanzibar\non August 27, 1896. It lasted only 38 to 45 minutes.';
    'The only letter in the English alphabet that\ndoes not appear in any U.S. state name is Q.';
    'A koala''s fingerprints are so similar to a human''s\nthat they could potentially contaminate a crime scene.';
    'The Earth''s atmosphere is composed of\nroughly 78% nitrogen and 21% oxygen.';
    'A ''jiffy'' is an actual unit of time, defined by some as the time\nit takes for light to travel one centimeter in a vacuum,\nwhich is about 3.3x10^(-11) seconds.';
    'The dot over the letters ''i'' and ''j'' is called a tittle.';
    'Before they are hatched, chick embryos use a temporary tooth called\nthe egg tooth to break through the shell.';
    'The official name for the animated character Pac-Man is actually\nPuck-Man in Japan, derived from the Japanese phrase paku-paku\n(to open and close the mouth).';
    'Marilyn Monroe had an IQ of 168, which is considered higher than\nthat of Albert Einstein (who had an estimated IQ of 160).';
    'The average cloud weighs over 1 million pounds\n(or over 450,000 kilograms). This weight is distributed across tiny\nwater droplets, which is why they stay afloat!'
    };
LOADING_MESSAGES_INTERVAL = 17; % [s]


% --- To be Changed ---
% Participant's data
INTEROCULAR_DISTANCE = 6.5; % [cm]; distance between each pupil center
NAME = 'TamakiArai';

% theta_s and set
ANGLE_OF_SCREEN_PLANE = 0; % [°]
SET = 0;



%% Parameters
% --- General ---
cmToPx = 1/CENTIMETER_PER_PIXEL; % Multiply a number[cm] by this to convert unit
theta_s = ANGLE_OF_SCREEN_PLANE;
theta_v_all = THETA_V_ALL;
repetition = REPETITION_OF_ONE_COMBINATION;
depthPerceptionTimes = DEPTH_PERCEPTION_TIMES;
trialsPerTheta_s = REPETITION_OF_ONE_COMBINATION * length(THETA_V_ALL);
res_x = winRect_stimuli(3); % Width resolution of screen [px]
res_y = 2*winRect_stimuli(4); % Height resolution of screen [px]. Halved y-resolution is extracted when using PsychImaging()
[xCenter_response, yCenter_response] = RectCenter(winRect_response);
allowedKeys = ALLOWED_KEYS;


% --- Loading Messages ---
loadingMessages = LOADING_MESSAGES(randperm(length(LOADING_MESSAGES))); % Randomize loading messages


% --- Data to be Collected ---
dataPerTheta_s = cell(1+trialsPerTheta_s, 14); % dataPerTheta_s{i, :} = {id[cm]|theta_s|theta_v|theta_v_prime(response visual angle)|depthPerceptionFlag|disparity_min|disparity_max|disparities|dots_for_L|dots_for_R|target_position|target_quadrant|response_quadrant|RT}
dataPerTheta_s{1, 1} = 'id[cm]';
dataPerTheta_s{1, 2} = 'theta_s';
dataPerTheta_s{1, 3} = 'theta_v';
dataPerTheta_s{1, 4} = 'theta_v_prime(response visual angle)';
dataPerTheta_s{1, 5} = 'depthPerceptionFlag';
dataPerTheta_s{1, 6} = 'disparity_min';
dataPerTheta_s{1, 7} = 'disparity_max';
dataPerTheta_s{1, 8} = 'disparities';
dataPerTheta_s{1, 9} = 'dots_for_L';
dataPerTheta_s{1, 10} = 'dots_for_R';
dataPerTheta_s{1, 11} = 'target_position';
dataPerTheta_s{1, 12} = 'target_quadrant';
dataPerTheta_s{1, 13} = 'response_quadrant';
dataPerTheta_s{1, 14} = 'RT';


% --- Participant's Data ---
id = INTEROCULAR_DISTANCE * cmToPx; % Interocular distance [px]
filename = sprintf('%s_set%d_s%d.xlsx', NAME, SET, ANGLE_OF_SCREEN_PLANE);


% --- Repeat and Randomize Every theta_v and Give Depth Perception Flags ---
% Repeat each element the specified number of times
theta_vRepeated = repelem(theta_v_all, repetition);

% Give depth perception flags
theta_vDepthPerception = zeros(2, length(theta_vRepeated));
for i = 0:length(theta_v_all)-1
    k = depthPerceptionTimes;
    for j = 1:repetition
        index = repetition*i+j;
        theta_vDepthPerception(1, index) = theta_vRepeated(index);
        if k > 0
            theta_vDepthPerception(2, index) = 1;
        end
        k = k - 1;
    end
end

% Shuffle every theta_v
idx = randperm(size(theta_vDepthPerception, 2));
theta_vDepthPerceptionShuffled = theta_vDepthPerception(:, idx);



%% Generate All Trials
disp('Generating trials...');
trialGeneration = tic;
trialGeneration_lm = tic;
lmIndex = 1;
for i = 1:trialsPerTheta_s
    % Loading message
    if lmIndex == 1 || toc(trialGeneration_lm) > LOADING_MESSAGES_INTERVAL
        % Show loading message
        Screen('TextSize', windowPtr_response, 30);
        DrawFormattedText(windowPtr_response, loadingMessages{lmIndex}, 'center', 'center', [0, 255, 0]);
        Screen('Flip', windowPtr_response);

        % Post process
        trialGeneration_lm = tic;
        lmIndex = lmIndex + 1;
        if lmIndex > length(loadingMessages)
            lmIndex = 1;
        end
    end

    % Select theta_v
    theta_vDepthPerception = theta_vDepthPerceptionShuffled(:, i);

    % Run TextureDisparityComply_TextureGradient_DrawDots()
    [circlePointsAll, target_position, target_quadrant, minDisparity, maxDisparity, disparities, dots_for_L, dots_for_R] = TextureDisparityComply_TextureGradient_DrawDots(cmToPx, id, theta_s, theta_vDepthPerception(1), res_x, res_y);
    
    % Store general data
    dataPerTheta_s{i+1, 1} = INTEROCULAR_DISTANCE;
    dataPerTheta_s{i+1, 2} = theta_s;
    dataPerTheta_s{i+1, 3} = theta_vDepthPerceptionShuffled(1, i);
    dataPerTheta_s{i+1, 5} = theta_vDepthPerceptionShuffled(2, i);
    dataPerTheta_s{i+1, 6} = minDisparity;
    dataPerTheta_s{i+1, 7} = maxDisparity;
    dataPerTheta_s{i+1, 8} = disparities;
    dataPerTheta_s{i+1, 9} = dots_for_L;
    dataPerTheta_s{i+1, 10} = dots_for_R;
    dataPerTheta_s{i+1, 11} = target_position;
    dataPerTheta_s{i+1, 12} = target_quadrant;  
end
disp('Trials generated.');
time_trialGeneration = toc(trialGeneration);
fprintf('Elapsed time: %.3ds\n', time_trialGeneration);

% Blackout response display and wait 3 seconds
Screen('FillRect', windowPtr_response, 0);
Screen('Flip', windowPtr_response);
WaitSecs(3);



%% Visual Search Task
fprintf('Experiment for s_%d° began. 5 is to be pressed.\n', theta_s);
overallExperiment = tic;
for i = 1:trialsPerTheta_s
    % --- Wait Until 5 Is Pressed ---
    % Display instruction
    Screen('TextSize', windowPtr_response, 80);
    text = sprintf('Press 5 to Start');
    DrawFormattedText(windowPtr_response, text, 'center', 'center', [255, 255, 255]);

    % Flip and display instruction
    Screen('Flip', windowPtr_response);

    % Loop begins
    taskStarts = false;
    while ~taskStarts
        % Hide and lock mouse
        HideCursor(windowPtr_response);
        SetMouse(xCenter_response, yCenter_response, windowPtr_response);

        % Check key
        [keyIsDown, ~, keyCode] = KbCheck(7); % Select keyboard;
        if keyIsDown
            % keyCode is a logical array of pressed keys
            if keyCode(KbName('5')) % Checks if '5' is pressed
                % Post process
                taskStarts = true;                
            end
        end
    end

    % Blackout response display
    Screen('FillRect', windowPtr_response, 0);
    Screen('Flip', windowPtr_response);


    % --- 1 Visual Search ---
    % --- For Left Eye ---
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 1); % Left -> 1
    % Arguments:
    % - 'SelectStereoDrawBuffer' : Command to choose which stereo buffer to draw into
    % - windowPtr                : Pointer to the currently opened onscreen window
    % - 1                        : Index of the stereo draw buffer (0 = right eye, 1 = left eye)
    % Returns:
    % - none (this function sets the active drawing buffer)
    % Purpose:
    % - Specifies which eye’s image (left or right) to draw to when using stereo display mode.
    %   Drawing commands that follow will only affect the selected buffer.
    Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 9}(1, :); dataPerTheta_s{i+1, 9}(2, :)], 1, [50, 50, 50], [res_x/2, res_y/4], 2);
    % Arguments:
    % - 'DrawDots'       : Psychtoolbox command to draw one or more dots on the screen
    % - windowPtr        : Pointer to the window where the dots will be drawn
    % - [dots_for_L(1, :); dots_for_L(2, :)] : 2×N matrix of dot positions [x; y] in pixels
    % - 1                : Diameter of each dot in pixels
    % - [0, 0, 255]      : RGB color of the dots [Red, Green, Blue] (blue in this case)
    % - [res_x/2, res_y/4] : Center offset for all dots, shifting their position on the screen
    %                        The center height for an image for one eye is
    %                        a quarter of res_y because an image for one
    %                        eye already has a halved y-resolution, res_y/2. To
    %                        make it its center, you need to further halve
    %                        it, obtaining res_y/4.
    % - 2                : Dot type (2 = high-quality anti-aliased circular dots)
    % Purpose:
    % - Draws blue dots for the left-eye image at specified coordinates, with optional center offset.


    % --- For Right Eye --- 
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 0); % Right -> 0
    Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 10}(1, :); dataPerTheta_s{i+1, 10}(2, :)], 1, [50, 50, 50], [res_x/2, res_y/4], 2);

   
    % --- Draw axis cross ---
    % You may not want to do this because the cross can be a cue for the angle of screen plane
    %{
    % cross_x
    cross_x = zeros(2, res_x + 1);
    j = 1;
    for x = -res_x/2 : res_x/2
        cross_x(1, j) = x;
        cross_x(2, j) = 0;
        j = j + 1;
    end

    % cross_y
    cross_y = zeros(2, res_y + 1);
    j = 1;
    for y = -res_y/2 : res_y/2
        for x = -1 : 1
            cross_y(1, j) = x;
            cross_y(2, j) = y;
            j = j + 1;
        end
    end
    
    % Select Buffer
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 1); % Left -> 1
    Screen('DrawDots', windowPtr_stimuli, cross_x, 1, [30, 30, 30], [res_x/2, res_y/4], 2);
    Screen('DrawDots', windowPtr_stimuli, cross_y, 1, [30, 30, 30], [res_x/2, res_y/4], 2);
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 0); % Right -> 0
    Screen('DrawDots', windowPtr_stimuli, cross_x, 1, [30, 30, 30], [res_x/2, res_y/4], 2);
    Screen('DrawDots', windowPtr_stimuli, cross_y, 1, [30, 30, 30], [res_x/2, res_y/4], 2);
    %}


    % --- Flip ---
    Screen('Flip', windowPtr_stimuli);
    % Arguments:
    % - 'Flip'       : Psychtoolbox command to update (refresh) the display window
    % - windowPtr    : Pointer to the window whose content will be shown
    % Returns:
    % - vbl (optional): The system timestamp (in seconds) when the flip occurred
    % Purpose:
    % - Displays everything that has been drawn to the window since the last flip.
    %   Psychtoolbox uses double buffering, so this command swaps the offscreen buffer
    %   (where drawing occurs) with the onscreen buffer (visible to the participant),
    %   ensuring smooth, flicker-free presentation.
    %   Long story short, it makes what you drew actually appear on the screen 
    %   by swapping the hidden back buffer to the visible front buffer, 
    %   synchronized with the screen s refresh.
    

    % --- Wait for Response ---
    % Start timer
    visualTask = tic;
    oneTrial = tic;

    % Loop begins
    taskEnds = false;
    while ~taskEnds
        % --- Lock Mouse ---
        SetMouse(xCenter_response, yCenter_response, windowPtr_response);


        % --- Check Key ---
        [keyIsDown, ~, keyCode] = KbCheck(7); % Select keyboard; 7
        % Arguments:
        % - 'KbCheck'     : Psychtoolbox function that checks the current state of the keyboard
        % Returns:
        % - keyIsDown     : Logical (true/false), true if any key is currently pressed
        % - ~             : Placeholder for the second output (key press time), ignored here
        % - keyCode       : Logical array indicating which keys are pressed (1 = pressed)
        % Purpose:
        % - Detects keypresses during an experiment loop, allowing user interaction or
        %   control (e.g., to break a loop when a specific key is pressed).
    
        if keyIsDown
            % keyCode is a logical array of pressed keys
            if any(keyCode(KbName(allowedKeys))) % Checks if any of the keys listed in 'allowedKeys' are currently pressed.
                % Collect RT
                RT = toc(visualTask); % Stop timer and store elapsed time
                dataPerTheta_s{i+1, 14} = RT;

                % Post process
                taskEnds = true;                

                % Collect response_quadrant
                pressedIndices = find(keyCode(KbName(allowedKeys))); 
                % Returns the indices of keys in 'allowedKeys' that are currently pressed.
                % Since allowedKeys have unique values, this only returns
                % one index.
                response_quadrant = pressedIndices;
                dataPerTheta_s{i+1, 13} = response_quadrant;

                % Pause for 0.1 seconds because it moves next too quickly
                % WaitSecs is more accurate than pause for precise timing in experiments
                WaitSecs(0.1);
            end
        end


        % --- Time Up ---
        if toc(visualTask) > TIMEUP
            taskEnds = true;
            RT = TIMEUP;
            dataPerTheta_s{i+1, 14} = RT;
            disp('Time is up');
        end
    end


    % --- Sign of the End of One Visual Search ---
    % Make a beep
    duration_beep = 0.1; % Duration of the beep
    %{
    fs_beep = 44100; % Sampling rate
    f_beep = 440; % Frequency of the beep
    t_beep = linspace(0, duration_beep, fs_beep * duration_beep);
    y_beep = sin(2*pi*f_beep*t_beep); % Sine wave
    sound(y_beep, fs_beep) % Play the tone
    %}
    
    % Show stimuli in a different color for a short time
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 1); % Left -> 1
    Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 9}(1, :); dataPerTheta_s{i+1, 9}(2, :)], 1, [10, 10, 10], [res_x/2, res_y/4], 2);
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 0); % Right -> 0
    Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 10}(1, :); dataPerTheta_s{i+1, 10}(2, :)], 1, [10, 10, 10], [res_x/2, res_y/4], 2);
    Screen('Flip', windowPtr_stimuli);
    WaitSecs(duration_beep);

    % Show the same stimuli
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 1); % Left -> 1
    Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 9}(1, :); dataPerTheta_s{i+1, 9}(2, :)], 1, [50, 50, 50], [res_x/2, res_y/4], 2);
    Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 0); % Right -> 0
    Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 10}(1, :); dataPerTheta_s{i+1, 10}(2, :)], 1, [50, 50, 50], [res_x/2, res_y/4], 2);
    Screen('Flip', windowPtr_stimuli);


    % --- One Depth Response ---
    if dataPerTheta_s{i+1, 5} == 1
        %{
        % For stimuli display to show only circles
        Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 1); % Left -> 1
        Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 9}(1, 1:circlePointsAll); dataPerTheta_s{i+1, 9}(2, 1:circlePointsAll)], 1, [50, 50, 50], [res_x/2, res_y/4], 2);
        Screen('SelectStereoDrawBuffer', windowPtr_stimuli, 0); % Right -> 0
        Screen('DrawDots', windowPtr_stimuli, [dataPerTheta_s{i+1, 10}(1, 1:circlePointsAll); dataPerTheta_s{i+1, 10}(2, 1:circlePointsAll)], 1, [50, 50, 50], [res_x/2, res_y/4], 2);
        Screen('Flip', windowPtr_stimuli);
        %}

        % For response display
        ShowCursor;
        dataPerTheta_s{i+1, 4} = DepthResponse(windowPtr_response, winRect_response);
    end
    time_oneTrial = toc(oneTrial);
    fprintf('Trial%d: %.3ds\n', i, time_oneTrial);


    % --- Blackout Stimuli Display ---
    % Fill the screen with black (RGB = 0)
    Screen('FillRect', windowPtr_stimuli, 0);

    % Flip to update the display (this shows the black screen)
    Screen('Flip', windowPtr_stimuli);


    % --- Blackout Response Display ---
    % Fill the screen with black (RGB = 0)
    Screen('FillRect', windowPtr_response, 0);

    % Flip to update the display (this shows the black screen)
    Screen('Flip', windowPtr_response);
end
time_overallVisualTask = toc(overallExperiment);
fprintf('Experiment for s_%d° ended. Elapsed time: %.3ds\n', theta_s, time_overallVisualTask);



%% Post Process
% --- Export to Excel ---
dataPerTheta_sSelected= dataPerTheta_s(:, [1, 2, 3, 4, 5, 6, 7, 11, 12, 13, 14]);
programPath = fileparts(mfilename('fullpath'));
folderPath = fullfile(programPath, 'data');
filepath = fullfile(folderPath, filename);
writecell(dataPerTheta_sSelected, filepath);


% --- Close Window ---
sca;
% =Screen('CloseAll')
% Closes the PTB window and restores your desktop, 
% otherwise the screen stays stuck in the Psychtoolbox window.
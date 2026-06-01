function [circlePointsAll, target_position, target_quadrant, minDisparity, maxDisparity, disparities, dots_for_L, dots_for_R] = TextureDisparityComply_TextureGradient_DrawDots(cmToPx, id, theta_s, theta_v, res_x, res_y)
    %% Constants
    % General
    DISTANCE_BETWEEN_OBSERVER_AND_SCREEN = 80.0; % [cm]; 80.0cm
    PADDING_X = 17; % [cm]; For left and right respectively; 17 recommended
    PADDING_Y = 3; % [cm]; For top and bottom respectively; 3 recommended
    
    

    %% Parameters (Usually use [px], [rad])
    % General
    D_s = DISTANCE_BETWEEN_OBSERVER_AND_SCREEN * cmToPx; % Distance between observer and screen [px]
    L = [-id/2, 0, -D_s]; % Position/Vector of left eye [px]
    R = [id/2, 0, -D_s]; % Position/Vector of right eye [px]
    theta_s = theta_s * pi/180; % [rad]; CONVERT UNIT!
    theta_v = theta_v * pi/180; % [rad]; CONVERT UNIT!
    pad_x = PADDING_X * cmToPx; % [px]
    pad_y = PADDING_Y * cmToPx; % [px]
    
    % Drawing circles and dots
    circlePointsAll = 0; % To be used to show only circles later
    target_position = []; % Will obtain the circle center of target; note that the y-axis is upside down!
    target_quadrant = 0; % From 1, 2, 3, 4
    image = []; % Will contain the stimuli image
    
    
    
    %% Run MakeStimuli_DotsInCircles_TextureGradient() to Make Stimuli
    [nCircles, circlePointsAll, target_position, target_quadrant, circleCenters, image] = MakeStimuli_DotsInCircles_TextureGradient(cmToPx, [res_x, res_y], [pad_x, pad_y]);
    
    
    
    %% Find Disparities
    % --- Initialization ---
    % Initialize an array to store disparities
    disparities = zeros(1, nCircles);
    
    % Add z-coordinates
    circleCenters(:, 3) = 0;
    
    % Separate each coordinate into (x, y, z)
    x = circleCenters(:, 1);
    y = circleCenters(:, 2);
    z = circleCenters(:, 3);
    
    
    % --- Prepare v ---
    % Rotate image hypothetically displayed on the unrotated screen by theta_v
    v = [x*cos(theta_v) - z*sin(theta_v), y, x*sin(theta_v) + z*cos(theta_v)];
    numAllPoints = size(v, 1); 
    
    
    % --- Find P_sL and P_sR ---
    for i = 1:numAllPoints 
        % --- Point P_v: A dot that appears on the visual plane v ---
        P_v = [v(i, 1), v(i, 2), v(i, 3)];
        
    
        % --- Find the Coordinates on the Display that Plots P_s for the Left Eye ---
        % Intersection point (P_s) of line LP_v and screen plane s
        dir_LP_v = P_v - L; % Direction vector of LP_v
        t_sL = (L(3) - L(1) * tan(theta_s)) / (dir_LP_v(1) * tan(theta_s) - dir_LP_v(3)); % Parameter that decides intersection P_s.
        P_sL = L + t_sL * dir_LP_v; % Position of intersection of left eye.
    
    
        % --- Find the Coordinates on the Display that Plots P_s for the Right Eye ---
        % Intersection point (P_s) of line RP_v and screen plane s
        dir_RP_v = P_v - R; % Direction vector of RP_v
        t_sR = (R(3) - R(1) * tan(theta_s)) / (dir_RP_v(1) * tan(theta_s) - dir_RP_v(3)); % Parameter that decides intersection P_s.
        P_sR = R + t_sR * dir_RP_v; % Position of intersection of right eye.
    
    
        % --- Calculate Disparity ---
        % Angle P_sL L P_sR (theta_L)
        vec_LP_sL = [P_sL(1) - L(1), P_sL(3) - L(3)]; % [x, z] of vec_LP_sL
        vec_LP_sR = [P_sR(1) - L(1), P_sR(3) - L(3)]; % [x, z] of vec_LP_sR
        cos_theta_L = dot(vec_LP_sL, vec_LP_sR) / (norm(vec_LP_sL) * norm(vec_LP_sR)); % Dot product
        theta_L = rad2deg(acos(cos_theta_L)); % [°]
    
        % Angle P_sL R P_sR (theta_R)
        vec_RP_sL = [P_sL(1) - R(1), P_sL(3) - R(3)]; % [x, z] of vec_RP_sL
        vec_RP_sR = [P_sR(1) - R(1), P_sR(3) - R(3)]; % [x, z] of vec_RP_sR
        cos_theta_R = dot(vec_RP_sL, vec_RP_sR) / (norm(vec_RP_sL) * norm(vec_RP_sR)); % Dot product
        theta_R = rad2deg(acos(cos_theta_R)); % [°]
    
        % Calculate disparity and store it
        disparity = abs(theta_L - theta_R); % [°]
        disparities(i) = disparity; % [°]
    end
    
    
    % --- Find Minimum and Maximum Disparities ---
    minDisparity = min(disparities);
    maxDisparity = max(disparities);
    
    
    
    %% Generate Visual Image v to be Shown on Screen
    % --- Initialization ---
    % Separate each coordinate into (x, y, z)
    x = image(:, 1);
    y = image(:, 2);
    z = image(:, 3);
    
    
    % --- Prepare v ---
    % Rotate image hypothetically displayed on the unrotated screen by theta_v
    v = [x*cos(theta_v) - z*sin(theta_v), y, x*sin(theta_v) + z*cos(theta_v)];
    numAllPoints = size(v, 1); 
    
    
    % --- Dots to Plot for L and R
    % Initialize matrices of dot positions for both left and right eyes
    dots_for_L = zeros(2, numAllPoints) ; % For left eye (x, y)
    dots_for_R = zeros(2, numAllPoints); % For right eye (x, y)
    
    for i = 1:numAllPoints 
        % --- Point P_v: A dot that appears on the visual plane v ---
        P_v = [v(i, 1), v(i, 2), v(i, 3)];
        
    
        % --- Find the Coordinates on the Display that Plots P_s for the Left Eye ---
        % Intersection point (P_s) of line LP_v and screen plane s
        dir_LP_v = P_v - L; % Direction vector of LP_v
        t_sL = (L(3) - L(1) * tan(theta_s)) / (dir_LP_v(1) * tan(theta_s) - dir_LP_v(3)); % Parameter that decides intersection P_s.
        P_sL = L + t_sL * dir_LP_v; % Position of intersection of left eye.
    
        % Rotate P_s back by -theta_s to plot P_s on the display
        dots_for_L(:, i) = [(P_sL(1) * cos(theta_s) + P_sL(3) * sin(theta_s)), P_sL(2)]'; 
        % If you look at the x'y' plane (s_theta), 
        % the position of the intersection on the display [x', y'] is expressed like this.
    
    
        % --- Find the Coordinates on the Display that Plots P_s for the Right Eye ---
        % Intersection point (P_s) of line RP_v and screen plane s
        dir_RP_v = P_v - R; % Direction vector of RP_v
        t_sR = (R(3) - R(1) * tan(theta_s)) / (dir_RP_v(1) * tan(theta_s) - dir_RP_v(3)); % Parameter that decides intersection P_s.
        P_sR = R + t_sR * dir_RP_v; % Position of intersection of right eye.
    
        % Rotate P_s back by -theta_s to plot P_s on the display
        dots_for_R(:, i) = [(P_sR(1) * cos(theta_s) + P_sR(3) * sin(theta_s)), P_sR(2)]';
        % If you look at the x'y' plane (s_theta), 
        % the position of the intersection on the display [x', y'] is expressed like this.
    end
    
    
    
    %% Compress Each Image for Stereodisplay
    % No need to round coordinates to integers
    %dots_for_L = round(dots_for_L);
    %dots_for_R = round(dots_for_R);
    
    % Delete even y-coordinates from dots_for_L and delete odd y-coordinates from dots_for_R 
    dots_for_L(:, mod(dots_for_L(2, :), 2) == 0) = []; % Show only odd-row dots for left eye to left eye
    dots_for_R(:, mod(dots_for_R(2, :), 2) == 1) = []; % Show only even-row dots for right eye to right eye
    
    % Halve rows for line-by-line display
    dots_for_L(2, :) = dots_for_L(2, :) / 2 + 1; % Halve odd y-coordinates
    dots_for_R(2, :) = dots_for_R(2, :) / 2 + 0; % Halve even y-coordinates
    % If, for example, the odd rows of the image shown to the right eye disappear, 
    % then by compressing the original right-eye image％s odd rows vertically by half, 
    % when it is later stretched, the odd rows that disappeared will be restored, 
    % and the image with the right-eye%s odd rows missing will be displayed 
    % for stereoscopic viewing. Therefore, the rows that disappear should be removed 
    % and compressed. 
    % However, in practice, since we are only showing coordinates with half the vertical 
    % resolution to the right and left eyes, the odd/even row issue may be irrelevant.
    
    
    % --- Adjustment for Line-By-Line Stereo Display ---
    % 1-pixel dots
    % A 1-pixel dot will be plotted for left eye at the center of display
    %dots_for_L = [dots_for_L, [0; 1]]; 
    % A 1-pixel dot will be plotted for right eye at the center of display
    %dots_for_R = [dots_for_R, [0; 0]];
    
    % Crosses
    % A cross will be plotted for left eye at the center of display
    %dots_for_L = [dots_for_L, [0, 0, 0, 0, 0, 0, 0; -3, -2, -1, 0, 1, 2, 3]]; 
    %dots_for_L = [dots_for_L, [-3, -2, -1, 0, 1, 2, 3; 0, 0, 0, 0, 0, 0, 0]];
    % A cross will be plotted for right eye at the center of display
    %dots_for_R = [dots_for_R, [0, 0, 0, 0, 0, 0, 0; -3, -2, -1, 0, 1, 2, 3]];
    %dots_for_R = [dots_for_R, [-3, -2, -1, 0, 1, 2, 3; 0, 0, 0, 0, 0, 0, 0]];
end
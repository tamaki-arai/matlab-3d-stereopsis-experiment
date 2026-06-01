function theta_response = DepthResponse(windowPtr, winRect)
    %% Constants
    ALLOWED_KEYS = {'8', '2', '6', '4'}; % For external keyboard
    
    
    
    %% Parameters
    allowedKeys = ALLOWED_KEYS;
    
    
    
    %% Show Depth Perception Display
    % --- Setup PTB ---
    [xCenter, yCenter] = RectCenter(winRect);
    res_x = winRect(3); % Width resolution of screen [px]
    res_y = winRect(4); % Height resolution of screen [px]
    
    
    % --- Rectangle Parameters ---
    rectWidth = 2; % [px]
    rectHeight = res_y - 20; % [px]
    
    
    % --- Set Initial Mouse Position ---
    startX = xCenter + (3/4)*(res_x/2);
    startY = yCenter;
    SetMouse(startX, startY, windowPtr); % Move mouse cursor to this position
    mx_before = startX;
    my_before = startY;
    
    
    % --- Main Loop ---
    responded = false; 
    while ~responded
        % --- Get Mouse Position ---
        [mx, my, buttons] = GetMouse(windowPtr); % I don't think you can select a mouse...
    
    
        % --- When Keyboard Is Used
        [keyIsDown, ~, keyCode] = KbCheck(7); % Select keyboard; 7
        if keyIsDown
            if any(keyCode(KbName(allowedKeys))) % Checks if any of the keys listed in 'allowedKeys' are currently pressed
                % Get mouse's argument
                CMx = mx - xCenter;
                CMy = my - yCenter;
                theta = atan2(CMy, CMx); % Angle in radians
        
                % Note that the y-axis is defined UPSIDEDOWN!
                if keyCode(KbName('8'))
                    alpha = - pi/180; % 1° upward
                    WaitSecs(0.02);
                elseif keyCode(KbName('2'))
                    alpha = + pi/180; % 1° downward
                    WaitSecs(0.02);
                elseif keyCode(KbName('6'))
                    alpha = - 10 * pi/180; % 10° upward
                    WaitSecs(0.02);
                elseif keyCode(KbName('4'))
                    alpha = + 10 * pi/180; % 10° downward
                    WaitSecs(0.02);
                end
        
                % Update mouse's position
                theta = theta + alpha;
                mx = xCenter + (rectHeight/2) * cos(theta);
                my = yCenter + (rectHeight/2) * sin(theta);
                SetMouse(mx, my, windowPtr);
            end
        end
    
    
        % --- When Mouse Is Out-of-bounds ---
        if mx < xCenter || mx > res_x
            mx = mx_before;
        end
        if my < 0 || my > res_y
            my = my_before;
        end
        SetMouse(mx, my, windowPtr);
    
    
        % --- Draw Bars ---
        % Find angle
        CMx = mx - xCenter;
        CMy = my - yCenter;
        theta = atan2(CMy, CMx); % Angle in radians
    
        % Initial gray line
        dotsInitialLine = zeros(2, rectHeight + 1);
        i = 1;
        for x = -rectHeight/2 : rectHeight/2
            dotsInitialLine(1, i) = x;
            dotsInitialLine(2, i) = 0;
            i = i + 1;
        end
        Screen('DrawDots', windowPtr, dotsInitialLine, 1, [128 128 128], [xCenter yCenter], 2);
    
        % Draw depth perception bar every time
        dotsBar = zeros(2, (rectWidth + 1) * (rectHeight + 1));
        i = 1;
        for x = -rectHeight/2 : rectHeight/2
            for y = -rectWidth/2 : rectWidth/2
                dotsBar(1, i) = x*cos(theta) - y*sin(theta);
                dotsBar(2, i) = x*sin(theta) + y*cos(theta);
                i = i + 1;
            end
        end
        Screen('DrawDots', windowPtr, dotsBar, 1, [255 255 255], [xCenter yCenter], 2);
    
        
        %{
        % Display coordinates as text
        Screen('TextSize', windowPtr, 100);
        % Arguments:
        % - 'TextSize'  : Command to set the current text font size
        % - windowPtr   : Pointer to the PTB window
        % - 40          : Font size in points (increase/decrease as needed)
        % Returns:
        % - None; this sets the text size for all subsequent text drawing
        % Purpose:
        % - Changes the size of any text drawn afterwards (e.g., DrawFormattedText)
    
        thetaText = sprintf('θ_v: %.3f°', -rad2deg(theta));
        DrawFormattedText(windowPtr, thetaText, 0, 100, [255 255 255]);
        % Arguments:
        % - windowPtr        : Pointer to the PTB window where text will be drawn
        % - thetaText        : String to be displayed on the screen
        % - 10               : X-position (in pixels) from the left edge of the window
        % - 20               : Y-position (in pixels) from the top edge of the window
        % - [255 255 255]    : Text color in RGB (here: white)
        % Returns:
        % - None; this function draws text into the window's back buffer
        % Purpose:
        % - Renders formatted text at the specified screen position. The text will not
        %   appear until Screen('Flip', ...) is called, which updates the display.
        %}
        
    
        % Flip and display bar
        Screen('Flip', windowPtr);
    
        % Store current mouse position
        mx_before = mx;
        my_before = my;
    
        % Check for click to exit
        if buttons(1)
            responded = true;
            theta_response = -rad2deg(theta);
        end

        %{
        % Respond by pressing 'ENTER'
        [keyIsDown, ~, keyCode] = KbCheck(7); % Select keyboard;
        if keyIsDown
            % keyCode is0 a logical array of pressed keys
            if keyCode(KbName('ENTER'))
                responded = true;
                theta_response = -rad2deg(theta);                
            end
        end
        %}
    end
end
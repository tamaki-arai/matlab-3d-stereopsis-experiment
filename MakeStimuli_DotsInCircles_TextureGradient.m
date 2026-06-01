function [nCircles, circlePointsAll, target_position, target_quadrant, circleCenters, image] = MakeStimuli_DotsInCircles_TextureGradient(cmToPx, resolutions, paddings)
    %% Constants
    % Drawing circles and dots
    NUMBER_OF_CIRCLE_ROWS = 6; % 6 recommended
    NUMBER_OF_CIRCLE_COLUMNS = 6; % 6 recommended
    INNER_RADIUS = 1.0; % [cm]; 1.0 recommended
    CIRCLE_OUTLINE_WIDTH = 0.1; % [cm]; 0.1 recommended
    NUMBER_OF_POINTS_ALONG_CIRCLE_OUTLINE_WIDTH = 10; % Number of points along a circle outline width
    NUMBER_OF_POINTS_ALONG_CIRCUMFERENCE = 1000; % Number of points along every circumference of a circle
    DOT_RADIUS = 0.2; % [cm]; 0.2 recommended
    RADIAL_PADDING_IN_CIRCLE = 0.1; % [cm]; 0.1 recommended
    GAP_BETWEEN_DOTS = 0.2; % [cm]; 0.2 recommended
    DOTS_PER_CIRCLE = 3; % 3 recommended
    SPECIAL_DOTS = 4; % 4 recommended
    MAX_TRIALS = 1e3; % To limit the number of generations of random numbers; 1e3 recommended
    NUMBER_OF_POINTS_ALONG_DOT_RADIUS = 10; % Number of points along a dot radius



    %% Parameters
    % General
    res_x = resolutions(1);
    res_y = resolutions(2);
    pad_x = paddings(1);
    pad_y = paddings(2);

    % Drawing circles and dots
    circleRows = NUMBER_OF_CIRCLE_ROWS;
    circleColumns = NUMBER_OF_CIRCLE_COLUMNS;
    nCircles = circleRows * circleColumns; % Number of circles to place
    r_inner = INNER_RADIUS * cmToPx; % Inner radius of circle
    r_outer = (INNER_RADIUS + CIRCLE_OUTLINE_WIDTH) * cmToPx; % Outer radius of circle
    r_dot = DOT_RADIUS * cmToPx; % Radius of a small dot
    pad_dot = RADIAL_PADDING_IN_CIRCLE * cmToPx;
    dotGap = GAP_BETWEEN_DOTS * cmToPx; % Circumference-to-circumference dot gap

    % Number of circle points
    circlePointsAll = nCircles * NUMBER_OF_POINTS_ALONG_CIRCLE_OUTLINE_WIDTH * NUMBER_OF_POINTS_ALONG_CIRCUMFERENCE;



    %% Generate Stimuli Image
    % --- Generate Circle Centers ---
    % Prepare storage
    circleCenters = zeros(nCircles, 2); % Store all circle centers
    idx = 1;
    
    % Grid setup
    cell_w = (res_x - 2 * pad_x) / circleColumns;  % Width of each grid cell
    cell_h = (res_y - 2 * pad_y) / circleRows;     % Height of each grid cell
    
    % Check if circles fit in grid
    if r_outer > cell_w/2 || r_outer > cell_h/2
        error('Circle radius too large: circle does not fit in its grid cell.');
    end
    
    % Compute coordinates of circle centers
    circleCenters_x = ((1:circleColumns) - (circleColumns + 1)/2) * cell_w; % Horizontal center positions
    circleCenters_y = -((1:circleRows) - (circleRows + 1)/2) * cell_h; % Vertical center positions
    % e.g.,
    % Compute horizontal (x) positions of circle centers
    % - (1:circleColumns): creates column indices [1, 2, 3, ...]
    % - Subtracting (circleColumns + 1)/2 recenters indices so that 0 is the screen center
    %   e.g., [1, 2, 3, 4, 5] - (5 + 1)/2 → [-2, -1, 0, 1, 2]
    %         [1, 2, 3, 4]    - (4 + 1)/2 → [-1.5, -0.5, 0.5, 1.5]
    % - Multiply by cell_w to convert from index spacing to pixel spacing
    %   e.g., [-2*cell_w, -cell_w, 0, cell_w, 2*cell_w]
    %         [-1.5*cell_w, -0.5*cell_w, 0.5*cell_w, 1.5*cell_w]
    % Result: evenly spaced x-coordinates centered around 0 (screen center)
    
    % Add jitter
    maxJitter_x = cell_w/2 - r_outer;
    maxJitter_y = cell_h/2 - r_outer;
    
    for i = 1:circleRows
        for j = 1:circleColumns
            jitter_x = (rand() - 0.5) * 2 * maxJitter_x;
            jitter_y = (rand() - 0.5) * 2 * maxJitter_y;
            % rand() generates a random number uniformly distributed BETWEEN 0 and 1 ((0,1)).
    
            % No-jitter/Complete-texture-gradient case
            %jitter_x = 0;
            %jitter_y = 0;
    
            circleCenters(idx, :) = [circleCenters_x(j) + jitter_x, circleCenters_y(i) + jitter_y];
            idx = idx + 1;
        end
    end
    
    
    % --- Give Thickness to Circles ---
    % Parameters
    numRadius_circle = NUMBER_OF_POINTS_ALONG_CIRCLE_OUTLINE_WIDTH; % Number of radii between inner and outer
    numTheta = NUMBER_OF_POINTS_ALONG_CIRCUMFERENCE; % Number of points along each circle
    theta = linspace(0, 2*pi, numTheta);
    
    % Prepare storage
    circlePoints_cell = cell(nCircles, 1); % Use a cell array to store each circle's points first (avoids resizing in loop)
    % Preallocation removes the warning "variable size changes each iteration"
    % and significantly improves performance for large loops.
    
    for i = 1:nCircles
        % Pick up one circle center
        cx = circleCenters(i, 1);  % Circle center (x)
        cy = circleCenters(i, 2);  % Circle center (y)
    
        % Generate radii between inner and outer edges to give thickness
        rValues_circle = linspace(r_inner, r_outer, numRadius_circle);
    
        % Preallocate points for this circle
        circumferencePoints = zeros(numRadius_circle * numTheta, 2);
        idx = 1;
    
        for r = rValues_circle
            xPoints = cx + r*cos(theta);
            yPoints = cy + r*sin(theta);
            circumferencePoints(idx : idx + numTheta - 1, :) = [xPoints', yPoints'];
            idx = idx + numTheta;
        end
    
        % Store this circle's points
        circlePoints_cell{i} = circumferencePoints;
    end
    
    % Combine all circle points in a cell into one matrix; cell → matrix
    circlePoints_matrix = vertcat(circlePoints_cell{:});
    
    
    % --- Draw Dots inside Circles ---
    maxTrials = MAX_TRIALS; % To avoid infinite loops
    specialCircle = randi(nCircles); % Randomly choose one circle
    totalDots = 0;
    
    % Prepare storage
    dotCenters_cell = cell(nCircles, 1);
    % Preallocation removes the warning "variable size changes each iteration"
    % and significantly improves performance for large loops.
    
    for i = 1:nCircles
        % Determine number of dots for this circle
        if i == specialCircle
            dotsPerCircle = SPECIAL_DOTS;
            
            % Obtain target_position
            target_position = circleCenters(i, :);
    
            % Obtain target_quadrant; Note that the y-axis is upside down!
            tcx = target_position(1);
            tcy = target_position(2);
            if tcx > 0 && tcy > 0
                target_quadrant = 4;
            elseif tcx < 0 && tcy > 0
                target_quadrant = 3;
            elseif tcx < 0 && tcy < 0
                target_quadrant = 2;
            elseif tcx > 0 && tcy < 0
                target_quadrant = 1;
            else
                error('Program halted: Target quadrant not found');
            end
        else
            dotsPerCircle = DOTS_PER_CIRCLE;
        end
    
        circleCenter = circleCenters(i, :);
        trial = 0;
    
        % Preallocate for this circle
        dotCentersPerCircle = zeros(dotsPerCircle, 2); 
        idx = 0;
    
        while idx < dotsPerCircle && trial < maxTrials
            trial = trial + 1;
            
            % Random candidate inside the circle (r_inner - r_dot margin)
            angle = 2*pi*rand();
            radius = (r_inner - r_dot - pad_dot) * sqrt(rand()); % Uniform distribution in circle
            % sqrt() distributes dots more densely as you go outward 
            % because if you distributed dots radially linearly they would cluster around the center too densely
            x = circleCenter(1) + radius*cos(angle);
            y = circleCenter(2) + radius*sin(angle);
            candidate = [x, y];
            
            % Check distance from existing dots
            if idx == 0
                ok = true;
            else
                d = sqrt(sum((dotCentersPerCircle(1 : idx, :) - candidate).^2, 2));
                ok = all(d >= 2*r_dot + dotGap);
                % Compute distances from the candidate dot to all existing dots in the circle:
                % - dotCentersPerCircle(1 : idx, :) - candidate : vector differences [dx, dy] to each dot
                % - .^2 and sum(..., 2) : compute squared Euclidean distance for each dot
                % - sqrt(...) : convert to actual Euclidean distance
                % Then check if candidate is far enough from all existing dots:
                % - ok = true if all distances are >= 2*r_dot, ensuring no overlap
            end
            
            if ok
                idx = idx + 1;
                dotCentersPerCircle(idx, :) = candidate;  % Fill preallocated array
            end
        end
    
        % Store dots in the overall array
        dotCenters_cell{i} = dotCentersPerCircle;
        totalDots = totalDots + idx;
    end
    
    % Check if number of dots is correct
    expectedDots = DOTS_PER_CIRCLE * (nCircles - 1) + SPECIAL_DOTS;
    if totalDots ~= expectedDots
        error('Program halted: Correct number of dots not generated');
    end
    
    % Combine all dot centers in a cell into one matrix; cell → matrix
    dotCenters_matrix = vertcat(dotCenters_cell{:});
    
    
    % --- Fill Dots ---
    % Parameter
    numRadius_dot = NUMBER_OF_POINTS_ALONG_DOT_RADIUS;
    
    % Prepare storage
    dotPoints_cell = cell(nCircles, 1); % Use a cell array to store each dot's points first (avoids resizing in loop)
    % Particularly, dotPoints_cell is A CELL OF CELLS.
    % Preallocation removes the warning "variable size changes each iteration"
    % and significantly improves performance for large loops.
    
    for i = 1:nCircles
        dotCentersPerCircle = dotCenters_cell{i};
        nDotsPerCircle = size(dotCentersPerCircle, 1);
        dotPointsPerCircle_cell = cell(nDotsPerCircle, 1);
        
        for j = 1:nDotsPerCircle
            dcx = dotCentersPerCircle(j, 1);
            dcy = dotCentersPerCircle(j, 2);
            
            % Generate several radii along a dot radius
            rValues_dot = linspace(0, r_dot, numRadius_dot);
        
            % Preallocate points for this dot
            radiusPoints = zeros(numRadius_dot * numTheta, 2);
            idx = 1;
            
            for r = rValues_dot
                % Use the same theta as in "% --- Give Thickness to Circles ---"
                xPoints = dcx + r*cos(theta);
                yPoints = dcy + r*sin(theta);
                radiusPoints(idx : idx + numTheta - 1, :) = [xPoints', yPoints'];
                idx = idx + numTheta;
            end
        
            dotPointsPerCircle_cell{j} = radiusPoints;
        end
    
        % Store this circle's points
        dotPoints_cell{i} = dotPointsPerCircle_cell;
    end
    
    % Combine all dot points in a cell into one matrix; cell → matrix
    % Step 1: Extract inner cells
    innerCells = cellfun(@(c) vertcat(c{:}), dotPoints_cell, 'UniformOutput', false);
    % Step 2: Concatenate all vertically
    dotPoints_matrix = vertcat(innerCells{:});
    
    
    
    %% Create Stimuli to Show (image) and Store their 3D Positions in v
    % Create stimuli in image
    circlePoints_matrix(:, 3) = 0; % Add z-coordinates
    image = circlePoints_matrix;
    dotPoints_matrix(:, 3) = 0; % Add z-coordinates
    image = [image; dotPoints_matrix]; % Now image has all the dots to show in pixels in three-dimensional space
end
weights = [0, 0.2,0.4, 0.5, 0.4]

stim_space = linspace(0, pi, 180)'; %the ' makes it a column vector, this is basically the x axis
    phi = linspace(0, pi, 5+1); %8 channels
    phi(end) = [];   % remove duplicate at 2π
    C = max(0, cos(2*(stim_space - phi))).^5;

C_stim_response = max(0, cos((2- phi))).^5;

figure
plot(2 *C_stim_response)
figure
plot(stim_space, C)

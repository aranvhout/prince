test_stim = p.stimval(p.test_trials);
############
figure
scatter(test_stim, est, 30, 'filled')
hold on
plot([0 180], [0 180], 'k--', 'LineWidth', 1.5)
axis equal
xlim([0 180]); ylim([0 180])
xlabel('True stimulus (deg)')
ylabel('Decoded stimulus (deg)')
title('TAFKAP decoding performance')
#############
trial = 5;                      
s = linspace(0,180,100);        
figure
plot(s, liks(trial,:), 'LineWidth', 2)
hold on
test_stim = p.stimval(p.test_trials);
xline(test_stim(trial), 'r--', 'LineWidth', 2)
xline(est(trial), 'k:', 'LineWidth', 2)
xlabel('Stimulus (deg)')
ylabel('Probability')
legend({'Likelihood', 'True stimulus', 'Decoded estimate'})
title(sprintf('Trial %d likelihood', trial))

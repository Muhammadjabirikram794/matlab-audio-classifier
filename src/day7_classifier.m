% DAY7_CLASSIFIER  Train an MLP (patternnet) on the 35 features and evaluate.
% Needs features.mat from Day 6 and the Deep Learning Toolbox.
% Run from the project root.
if ~exist('results', 'dir'), mkdir('results'); end

load('features.mat', 'X', 'y', 'names');     % X: clips x 35, y: categorical labels
classes = categories(y);
nC = numel(classes);
fprintf('Loaded %d clips x %d features, classes: %s\n', size(X,1), size(X,2), strjoin(classes', ', '));

%% 1. Train three times with different seeds (shows how stable the result is)
seeds = [1 2 3];
testAcc = zeros(size(seeds));
for s = 1:numel(seeds)
    R = trainOnce(X, y, classes, seeds(s));
    testAcc(s) = R.testAcc;
    fprintf('Seed %d: train %.1f %% | validation %.1f %% | test %.1f %%\n', ...
        seeds(s), 100*R.trainAcc, 100*R.valAcc, 100*R.testAcc);
    if s == 1, Rmain = R; end                  % keep seed 1 as the main model
end
fprintf('\nTest accuracy over %d seeds: mean %.1f %%, std %.1f %%\n', ...
    numel(seeds), 100*mean(testAcc), 100*std(testAcc));

%% 2. Detailed results for the main model (seed 1)
figure('Name', 'Confusion matrix (test set)');
confusionchart(y(Rmain.testIdx), Rmain.pred(Rmain.testIdx));
title(sprintf('Test set confusion matrix, accuracy %.1f %%', 100*Rmain.testAcc));
exportgraphics(gcf, fullfile('results', 'day7_confusion_matrix.png'), 'Resolution', 200);

figure('Name', 'Training performance');
plotperform(Rmain.tr);
exportgraphics(gcf, fullfile('results', 'day7_training_curve.png'), 'Resolution', 200);

% Precision and recall per class on the test set
CM = confusionmat(y(Rmain.testIdx), Rmain.pred(Rmain.testIdx), 'Order', classes);
precision = diag(CM) ./ max(sum(CM, 1)', 1);
recall    = diag(CM) ./ max(sum(CM, 2), 1);
T = table(classes, precision, recall);
disp(T);
writetable(T, fullfile('results', 'day7_precision_recall.csv'));

%% 3. Save the model for Day 8
net = Rmain.net;  mu = Rmain.mu;  sg = Rmain.sg;
trainIdx = Rmain.trainIdx;  valIdx = Rmain.valIdx;  testIdx = Rmain.testIdx;
save('model.mat', 'net', 'mu', 'sg', 'classes', 'trainIdx', 'valIdx', 'testIdx');
disp('Day 7 done. model.mat and plots saved.');

%% ---------------------------------------------------------------- local function
function R = trainOnce(X, y, classes, seed)
rng(seed);
N = size(X, 1);

% Stratified 70 / 15 / 15 split
cv1 = cvpartition(y, 'HoldOut', 0.30);
trainIdx = find(training(cv1));
rest = find(test(cv1));
cv2 = cvpartition(y(rest), 'HoldOut', 0.50);
valIdx  = rest(training(cv2));
testIdx = rest(test(cv2));

% Standardise using TRAINING data only
mu = mean(X(trainIdx, :), 1);
sg = std(X(trainIdx, :), 0, 1);
sg(sg == 0) = 1;
Xn = (X - mu) ./ sg;

% One-hot targets (classes x clips)
T = full(ind2vec(double(y)', numel(classes)));

net = patternnet([64 32]);
net.divideFcn = 'divideind';
net.divideParam.trainInd = trainIdx;
net.divideParam.valInd   = valIdx;
net.divideParam.testInd  = testIdx;
net.trainParam.showWindow = false;
[net, tr] = train(net, Xn', T);

scores = net(Xn');
[~, k] = max(scores, [], 1);
pred = categorical(classes(k(:)), classes);

R.net = net;  R.tr = tr;  R.pred = pred;
R.mu = mu;  R.sg = sg;
R.trainIdx = trainIdx;  R.valIdx = valIdx;  R.testIdx = testIdx;
R.trainAcc = mean(pred(trainIdx) == y(trainIdx));
R.valAcc   = mean(pred(valIdx)   == y(valIdx));
R.testAcc  = mean(pred(testIdx)  == y(testIdx));
end
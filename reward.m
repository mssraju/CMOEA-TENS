function [Q] = reward(Q,Off,t,action,count)
    CV = sum(max(0,Off.cons),2);
    rf = length(find(CV==0))/length(Off);
    
    % Simulate reward for chosen action (using true reward distribution)
    
    reward = mean([rf,count]);
  
    % Update estimates of mean reward for chosen action
    Q(action) = Q(action) + reward ;  % Incremental averaging
end
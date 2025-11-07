function [Population,action] =  MAB(Population1,Population2,Population3,Q,num_strategies,Generation,maxgen,gen,e,d)
   
    epsilon = e / (1 + d * gen);
    if Generation+(maxgen-Generation)/2>gen || rand < epsilon
        % Explore: Choose a random strategy
        action = randi(num_strategies);
    else
        % Exploit: Choose the strategy with the highest estimated reward
        [~, action] = max(Q);
    end
    if action == 1
        Population = Population1;
    elseif action == 2
        Population = Population2;
    elseif action == 3
        Population = Population3;
    end    
    
    
    
end
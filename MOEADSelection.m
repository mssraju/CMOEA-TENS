function [Population,Z,Offspring] = MOEADSelection(Population,Problem,W,Z,B)
    for i = 1 : Problem.N
        % Choose the parents
        if rand < 0.9
            P = B(i,randperm(size(B,2)));
        else
            P = randperm(Problem.N);
        end

        % Generate an offspring
        Offspring(i) = OperatorDE(Problem,Population(i),Population(P(1)),Population(P(2)));

        % Update the ideal point
        Z = min(Z,Offspring(i).obj);

        g_old  = max(abs(Population(P).objs-repmat(Z,length(P),1)).*W(P,:),[],2);
        g_new  = max(repmat(abs(Offspring(i).obj-Z),length(P),1).*W(P,:),[],2);
        Population(P(find(g_old>=g_new,2))) = Offspring(i);
        
    end    
end
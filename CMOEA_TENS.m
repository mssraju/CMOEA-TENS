classdef CMOEA_TENS < ALGORITHM
    % <algorithm> <M>
    % M Ensemble based CMOEA with 3rd population based Offspring Generation

    %------------------------------- Reference --------------------------------
    % Sri Srinivasa Raju M
    %------------------------------- Copyright --------------------------------
    % Copyright (c) 2018-2019 BIMK Group. You are free to use the PlatEMO for
    % research purposes. All publications which use this platform or any code
    % in the platform should acknowledge the use of "PlatEMO" and reference "Ye
    % Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin, PlatEMO: A MATLAB platform
    % for evolutionary multi-objective optimization [educational forum], IEEE
    % Computational Intelligence Magazine, 2017, 12(4): 73-87".
    %--------------------------------------------------------------------------
    methods
            function main(Algorithm,Problem)
                %% Generate the sampling points and random population
                TPop         = Problem.Initialization();
                Population   = Problem.Initialization();
                Population1  = Problem.Initialization();
                Population2  = Problem.Initialization();
                [W,Problem.N]= UniformPoint(Problem.N,Problem.M);
                T            = ceil(Problem.N/10);
                B            = pdist2(W,W);
                [~,B]        = sort(B,2);
                B            = B(:,1:T);
                Z            = min(Population.objs);
                Z1           = min(Population1.objs);
                Zh           = min(TPop.objs);
                cv           = overall_cv(Population.cons);
                wa           = 0;
                % Epsilon CHT
                tao              = 0.05;
                epsilon_k        = max(cv);
                alpha            = 0.95;
                Tc               = 0.9 * ceil(Problem.maxFE/Problem.N);
                cp               = 2;
                nr               = 2;
                %%
                % Number of arms (environmental selection strategies)
                num_strategies   = 3;
                maxgen           = Problem.maxFE/Problem.N;
                % Initialize estimates of mean reward for each strategy
                Q                = zeros(1, num_strategies);
                Gene             = 1;
                gen              = 4;
                e                = 0.1;
                d                = 0.001;
                action           = 0;
                count            = 0;
                count1           = 0;
                count2           = 0;
                %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
                %% Optimization
               while Algorithm.NotTerminated(Population)
                % Offspring Generation Strategy
                    if  wa==1     
                        [Pop,action]               = MAB(Population,Population1,Population2,Q,num_strategies,Gene,maxgen,gen,e,d);
                        Off                        = AdapativeOffspring(Pop,Problem,B);
                        cv                         = sum(max(0,TPop.cons),2);
                        rf                         = sum(cv <= 1e-6) / Problem.N;
                        epsilon_k                  = update_epsilon(tao,epsilon_k,max(cv),rf,alpha,gen,Tc,cp);
                        [TPop,Z,~]                 = EPCHT(TPop,Off,B,W,Problem,epsilon_k,Z,nr);
                    else
                % Helping Population to help main population to cross the infeasible barriers
                        [TPop,Zh,Off]              = MOEADSelection(TPop,Problem,W,Zh,B);
                        znadh(gen+1,:)             = max(TPop.objs,[],1);
                    end 
                % Environmental Selections
                % Population 1 is maintaining by Episilon Constrained Handling Technique
                    [Population,~,count]           = Second_Stage_EnvironmentalSelection([Population,Off],Problem.N,1);
                % Population 2 is maintaining by DCDSort
                    [Population1,Z1,count1]        = Association([Population1,Off],W,Z1,Problem);
                % Population 3 is maintaining by Ranking based CHT
                    MPop               = [Population2,Off];
                    CV                 = sum(max(0,MPop.cons),2);
                    DistanceValue      = F_distance_SF(MPop.objs,CV,Problem.M);
                    [~,rank]           = sort(DistanceValue,'ascend'); 
                    count2             = length(find(rank(1:Problem.N)>Problem.N));
                    Population2        = MPop(rank(1:Problem.N));  
                    if wa==1
                          [Q]          = reward(Q,Off,gen,action,mean([count1,count2,count])/Problem.N); 
                    end    
                % Strategy for shifting resourcing   
                    if wa~=1
                         [wa,znadh,Gene]  = Strategy(gen,TPop,znadh,wa);
                    end
                   gen=gen+1;
                % Selecting Best Population
                   if Problem.FE >= Problem.maxFE
                        Population = BestPop(TPop,Population,Population1,Population2);
                   end
               end
            end  
    end
end
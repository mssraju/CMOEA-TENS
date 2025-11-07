function [wa,znad2,Generation]=Strategy(gen,TPop,znad2,wa)
        znad2(gen,:)  =  max(TPop.objs,[],1);
        if gen>50 && wa==0
            if pdist2(znad2(gen,:),znad2(gen-50,:),'euclidean')<=1e-3
                wa=1;
                Generation=gen;
            else
                Generation=1;
            end
        
        else
            Generation=1;
        end    
           
end
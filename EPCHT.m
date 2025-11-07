function [Population,Z,count] = EPCHT(Population,Offspring,B,W,Problem,epsilon_k,Z,nr)
      count=0;
      Z=min(Z,min(Offspring.objs,[],1));           
      for i = 1 : Problem.N
        % Choose the parents
        if rand < 0.9
            P = B(i,randperm(size(B,2)));
        else
            P = randperm(Problem.N);
        end
        g_old = max(abs(Population(P).objs-repmat(Z,length(P),1)).*W(P,:),[],2);
        g_new = max(repmat(abs(Offspring(i).obj-Z),length(P),1).*W(P,:),[],2);
        cv_old = overall_cv(Population(P).cons);
        cv_new = overall_cv(Offspring(i).con) * ones(length(P),1); 
        if ~isempty(P(find(((g_old >= g_new) & (((cv_old <= epsilon_k) & (cv_new <= epsilon_k)) | (cv_old == cv_new)) | (cv_new < cv_old) ), nr)))
            count=count+1;
        end
        Population(P(find(((g_old >= g_new) & (((cv_old <= epsilon_k) & (cv_new <= epsilon_k)) | (cv_old == cv_new)) | (cv_new < cv_old) ), nr))) = Offspring(i);
      end
end
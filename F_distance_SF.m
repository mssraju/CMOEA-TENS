function DistanceValue = F_distance_SF(FunctionValue,CV,M)

    [N,M] = size(FunctionValue);
    PopObj = FunctionValue;
%%  sumof OBJECTIVE
      
%     fmax   = znad;
    fmin   = repmat(min(PopObj,[],1),N,1);
    PopObj = (PopObj-fmin); %./(fmax-fmin); 
    fpr    = mean(PopObj,2);
    [~,rank] = sortrows([CV,fpr],[1,2]);
    
    
    DistanceValue = zeros(1,N);                             
    

    for j = 2 : N

        SFunctionValue = max(PopObj(rank(1:j-1),:),repmat(PopObj(rank(j),:),(j-1),1));
        
        Distance = inf(1,j-1);
            
        for i = 1 : (j-1)
            Distance(i) = norm(SFunctionValue(i,:)-PopObj(rank(j),:))/M;
        end
           
        Distance = [Distance,ones(1,N-1-length(Distance))];
        DistanceValue(rank(j)) = exp(-min(Distance))+length(find(Distance==0))/N;
    end
  
    
end   
  

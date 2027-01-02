--Obligatory Summon
local s,id=GetID()
local LOC=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost) e:SetTarget(s.target) e:SetOperation(s.activate) c:RegisterEffect(e)
end
s.listed_names={CARD_RA}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.PayLPCost(tp,Duel.GetLP(tp)//2)
end
function s.spfilter(c,e,tp,tc)
 return c:IsMonster() and c:GetOriginalRace()==tc:GetOriginalRace()
 and c:GetOriginalAttribute()==tc:GetOriginalAttribute() and c:GetOriginalLevel()==tc:GetOriginalLevel()
 and not c:IsCode(tc:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.filter(c,e,tp)
 return c:IsFaceup() and c:IsLevelAbove(5)
 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOC,0,1,nil,e,tp,c)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOC)
end
function s.hasra(tp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_RA,10000080,10000090),tp,LOCATION_MZONE,0,1,nil)
end
function s.raexception(c,e,tp,hasra)
 return not hasra and c:IsCode(CARD_RA) and c:IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP)
end
function s.spfilter2(c,e,tp,hasra)
 if not c:IsMonster() or not c:IsRace(RACE_DIVINE) then return false end
 return (not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,c:GetCode()),tp,LOCATION_MZONE,0,1,nil)
 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)) or s.raexception(c,e,tp,hasra)
end
function s.splimit(e,c)
 return not c:IsRace(e:GetLabel())
end
function s.applylock(c,tp,race)
 local el=Effect.CreateEffect(c)
 el:SetType(EFFECT_TYPE_FIELD)
 el:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 el:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 el:SetTargetRange(1,0) el:SetLabel(race) el:SetTarget(s.splimit)
 el:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(el,tp)
end
function s.efilter(e,tc,p,reason,re)
 return re and (reason&REASON_EFFECT)~=0 and (reason&(REASON_DESTROY|REASON_RELEASE|REASON_COST|REASON_MATERIAL))==0 and Duel.GetCurrentPhase()==PHASE_END
 and re:IsActivated() and re:GetCode()==EVENT_PHASE+PHASE_END
 and re:GetHandler()==tc and re:GetOwner()==tc
end
function s.protect(c,tp)
 local g=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsRace,RACE_DIVINE),tp,LOCATION_MZONE,0,nil)
 for tc in g:Iter() do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetCode(EFFECT_CANNOT_TO_GRAVE) e1:SetRange(LOCATION_MZONE)
  e1:SetValue(s.efilter)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
 end
end
function s.activate(e,tp)
 local c=e:GetHandler()
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
 if not tc then return end
 local race=tc:GetOriginalRace()
 local sc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOC,0,1,1,nil,e,tp,tc):GetFirst()
 local first=0
 if sc then first=Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP) end
 -- "also": the lock applies independently once a source Type was selected.
 s.applylock(c,tp,race)
 if first==0 or not sc:IsRace(RACE_DIVINE) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 -- Check actual Ra family after the first successful Summon, not at activation.
 local hasra=s.hasra(tp)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter2),tp,LOC,0,nil,e,tp,hasra)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 local sp=g:Select(tp,1,1,nil):GetFirst()
 if not sp then return end
 local exception=s.raexception(sp,e,tp,hasra)
 if Duel.SpecialSummon(sp,0,tp,tp,exception,false,POS_FACEUP)>0 and exception then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE) e1:SetCode(EFFECT_SET_ATTACK)
  e1:SetValue(4000) e1:SetReset(RESET_EVENT|RESETS_STANDARD) sp:RegisterEffect(e1)
  local e2=e1:Clone() e2:SetCode(EFFECT_SET_DEFENSE) sp:RegisterEffect(e2)
 end
 -- Both listed additional effects are resolved in sequence after the optional choice.
 s.protect(c,tp)
end

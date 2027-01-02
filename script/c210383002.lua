--Worm Fusion
local s,id=GetID()
s.listed_series={0x3e}
s.listed_names={90075978}
function s.initial_effect(c)
 local e1=Fusion.CreateSummonEff({handler=c,fusfilter=aux.FilterBoolFunction(Card.IsRace,RACE_REPTILE),extrafil=s.fextra,extratg=s.extratg})
 e1:SetCountLimit(1,id)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_PHASE+PHASE_END)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.setcon)
 e2:SetCost(aux.bfgcost)
 e2:SetTarget(s.settg)
 e2:SetOperation(s.setop)
 c:RegisterEffect(e2)
end
function s.worm(c) return c:IsMonster() and c:IsSetCard(0x3e) and c:IsRace(RACE_REPTILE) end
function s.fieldworm(c,tp)
 return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and s.worm(c)
end
function s.originallevel(c)
 return math.max(0,c:GetOriginalLevel())
end
function s.fcheck(tp,sg,fc)
 local n=sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)
 if n==0 then return true end
 local g=sg:Filter(s.fieldworm,nil,tp)
 return #g>0 and n<=g:GetSum(s.originallevel)
end
function s.exfilter(c) return s.worm(c) and c:IsAbleToGrave() end
function s.fextra(e,tp,mg)
 if not mg:IsExists(s.fieldworm,1,nil,tp) then return nil end
 return Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_DECK,0,nil),s.fcheck
end
-- Native Ash checks possible operation info, not a global compatibility table.
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
 local v=SUMMON_TYPE_FUSION|MATERIAL_FUSION
 local mg=Duel.GetFusionMaterial(tp):Filter(Card.IsCanBeFusionMaterial,nil,nil,v)
 local ex=s.fextra(e,tp,mg)
 if not ex or #ex==0 then return end
 local fg=mg:Filter(s.fieldworm,nil,tp)
 mg:Merge(ex)
 mg:Match(aux.NOT(Card.IsImmuneToEffect),nil,e)
 Fusion.ExtraGroup=ex
 Fusion.CheckAdditional=s.fcheck
 local ok=false
 for fc in aux.Next(fg) do
  for dc in aux.Next(ex) do
   if mg:IsContains(fc) and mg:IsContains(dc) then
    local gc=Group.FromCards(fc,dc)
    if Duel.IsExistingMatchingCard(Fusion.SummonEffFilter,tp,LOCATION_EXTRA,0,1,nil,aux.FilterBoolFunction(Card.IsRace,RACE_REPTILE),e,tp,mg,gc,tp,v,false,false,POS_FACEUP,nil) then
     ok=true
     break
    end
   end
  end
  if ok then break end
 end
 Fusion.CheckAdditional=nil
 Fusion.ExtraGroup=nil
 if ok then Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK) end
end
function s.nonreptile(c) return c:IsMonster() and not c:IsRace(RACE_REPTILE) end
function s.setcon(e,tp)
 return Duel.IsExistingMatchingCard(Card.IsMonster,tp,LOCATION_GRAVE,0,1,nil)
 and not Duel.IsExistingMatchingCard(s.nonreptile,tp,LOCATION_GRAVE,0,1,nil)
end
function s.setfilter(c) return c:IsCode(90075978) and c:IsSSetable() end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SSet(tp,g) end
end

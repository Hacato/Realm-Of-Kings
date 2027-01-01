--Chemicalize Wing
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_DESTROYED)
 e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCondition(s.con)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end
s.listed_series={0x1a05}
function s.cfilter(c,tp)
 return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
  and (c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp))
end
function s.con(e,tp,eg) return eg:IsExists(s.cfilter,1,nil,tp) end
function s.costfilter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsAbleToDeckAsCost() end
-- Require three DISTINCT cards representing one of each of the three Types.
function s.three(g)
 if #g~=3 then return false end
 local cards={}
 for tc in g:Iter() do cards[#cards+1]=tc end
 for _,p in ipairs(cards) do
  if p:IsRace(RACE_PYRO) then
   for _,a in ipairs(cards) do
    if p~=a and a:IsRace(RACE_AQUA) then
     for _,t in ipairs(cards) do
      if t~=p and t~=a and t:IsRace(RACE_THUNDER) then return true end
     end
    end
   end
  end
 end
 return false
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,3,nil)
 local triple=s.three(g)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
 e:SetLabel(triple and g:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)==3 and 1 or 0)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
 if e:GetLabel()==1 then
  Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
  Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
 end
end
function s.spfilter(c,e,tp) return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsLevelAbove(7) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
 if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 or e:GetLabel()~=1 then return end
 Duel.BreakEffect()
 local dg=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
 if #dg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.Destroy(dg,REASON_EFFECT) end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
  if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
 end
end

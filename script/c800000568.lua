--Volcalize Ifrit
local s,id=GetID()
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCategory(CATEGORY_EQUIP|CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
 e1:SetCountLimit(1,id)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end
function s.fire(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) end
function s.rel(c) return c:IsFaceup() and s.fire(c) and c:IsReleasable(REASON_COST) end
function s.rescon(g,e,tp,mg) return Duel.GetMZoneCount(tp,g)>0 end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.rel,tp,LOCATION_MZONE,0,nil)
 return aux.SelectUnselectGroup(g,e,tp,1,3,s.rescon,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.rel,tp,LOCATION_MZONE,0,nil)
 local sg=aux.SelectUnselectGroup(g,e,tp,1,3,s.rescon,1,tp,HINTMSG_RELEASE,nil,nil,true)
 if #sg==0 then return false end
 sg:KeepAlive();e:SetLabelObject(sg);return true
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 local n=0
 for _,r in ipairs({RACE_PYRO,RACE_AQUA,RACE_THUNDER}) do
  if g:IsExists(Card.IsRace,1,nil,r) then n=n+1 end
 end
 Duel.Release(g,REASON_COST)
 g:DeleteGroup()
 if n>0 then
  local ef=Effect.CreateEffect(c)
  ef:SetType(EFFECT_TYPE_SINGLE)
  ef:SetCode(EFFECT_UPDATE_ATTACK)
  ef:SetValue(n*400)
  ef:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE&~RESET_TOFIELD)
  c:RegisterEffect(ef)
 end
end
function s.eqtfilter(c,tc,tp) return c:IsType(TYPE_EQUIP) and not c:IsForbidden() and c:CheckUniqueOnField(tp) and c:CheckEquipTarget(tc) end
function s.eqmonster(c,tp) return c:IsFaceup() and s.fire(c) and Duel.IsExistingMatchingCard(s.eqtfilter,tp,LOCATION_DECK,0,1,nil,c,tp) end
function s.spfilter(c,e,tp) return s.fire(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.rec(c) return s.fire(c) and c:IsAbleToDeck() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) end
function s.mode(c,e,tp)
 if not s.fire(c) or not c:IsRace(R) or not c:IsAbleToGraveAsCost() then return false end
 if c:IsRace(RACE_PYRO) then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.eqmonster,tp,LOCATION_MZONE,0,1,nil,tp) end
 if c:IsRace(RACE_AQUA) then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
 return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.mode,tp,LOCATION_HAND,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.mode,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
 e:SetLabel(tc:IsRace(RACE_PYRO) and 1 or tc:IsRace(RACE_AQUA) and 2 or 3)
 Duel.SendtoGrave(tc,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local n=e:GetLabel()
 if n==1 then Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_DECK)
 elseif n==2 then Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 else Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_GRAVE|LOCATION_REMOVED) end
end
function s.op(e,tp)
 local n=e:GetLabel()
 if n==1 then
  if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
  local tc=Duel.SelectMatchingCard(tp,s.eqmonster,tp,LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
  if not tc then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
  local ec=Duel.SelectMatchingCard(tp,s.eqtfilter,tp,LOCATION_DECK,0,1,1,nil,tc,tp):GetFirst()
  if ec then Duel.Equip(tp,ec,tc,true) end
 elseif n==2 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 else
  local g=Duel.GetMatchingGroup(s.rec,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,nil)
  if #g<2 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(g:Select(tp,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end

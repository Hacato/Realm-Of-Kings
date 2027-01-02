--Magnet Psychic Armor
local s,id=GetID()
local SET,HEAD=0xf102,210183801
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetHintTiming(TIMING_MAIN_END)
 e2:SetCondition(s.forcecon)
 e2:SetCost(Cost.SelfBanish)
 e2:SetOperation(s.forceop)
 c:RegisterEffect(e2)
end
s.listed_names={HEAD}
s.listed_series={SET}
function s.spfilter(c,e,tp)
 return c:IsSetCard(SET) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.eqfilter(c,tp)
 return c:IsSetCard(SET) and c:IsMonster() and not c:IsForbidden() and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
function s.head(c) return c:IsFaceup() and c:IsCode(HEAD) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.head(chkc) end
 local sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
 local eq=Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(s.head,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,tp)
 if chk==0 then return sp or eq end
 local mode=sp and (eq and Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1)) or 0) or 1
 e:SetLabel(mode)
 if mode==0 then
  e:SetProperty(0)
  e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_EQUIP)
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
 else
  e:SetProperty(EFFECT_FLAG_CARD_TARGET)
  e:SetCategory(CATEGORY_EQUIP)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
  Duel.SelectTarget(tp,s.head,tp,LOCATION_MZONE,0,1,1,nil)
  Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
 end
end
function s.equip(e,tp,eq,tc,step)
 if not eq:CheckUniqueOnField(tp,LOCATION_SZONE) then return false end
 Duel.Equip(tp,eq,tc,true,step or false)
 if eq:GetEquipTarget()~=tc then return false end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_EQUIP_LIMIT)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 e1:SetValue(function(e,c) return c==e:GetLabelObject() end)
 e1:SetLabelObject(tc)
 eq:RegisterEffect(e1)
 return true
end
function s.op(e,tp)
 if e:GetLabel()==0 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
  local tc=g:GetFirst()
  if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
  aux.DelayedOperation(tc,PHASE_END,id,e,tp,function(ag) Duel.Destroy(ag,REASON_EFFECT) end)
  if tc:IsFaceup() and tc:IsCode(HEAD) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
   Duel.BreakEffect()
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
   local eq=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
   if eq then s.equip(e,tp,eq,tc) end
  end
 else
  local tc=Duel.GetFirstTarget()
  if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
  local n=math.min(4,(Duel.GetLocationCount(tp,LOCATION_SZONE)))
  local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,tp)
  if n<1 or #g==0 then return end
  local function rescon(sg) -- Unique named Armor pieces cannot be equipped twice at once.
   return not sg:IsExists(function(c)
    local code=c:GetOriginalCode()
    return code>=210183801 and code<=210183811 and sg:FilterCount(Card.IsOriginalCode,c,code)>0
   end,1,nil)
  end
  local sg=aux.SelectUnselectGroup(g,e,tp,1,n,rescon,1,tp,HINTMSG_EQUIP)
  if #sg==0 then return end
  for eq in sg:Iter() do s.equip(e,tp,eq,tc,true) end
  Duel.EquipComplete()
 end
end
function s.forcecon(e,tp)
 local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 return Duel.IsTurnPlayer(1-tp) and Duel.IsPhase(PHASE_MAIN1) and #g>0 and g:FilterCount(function(c) return c:IsFaceup() and c:IsSetCard(SET) end,nil)==#g
end
function s.forceop(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 Duel.SkipPhase(1-tp,PHASE_MAIN1,RESET_PHASE|PHASE_END,1)
 for tc in g:Iter() do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_MUST_ATTACK)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
 end
end

ROKTravelers=ROKTravelers or {}
local T=ROKTravelers
T.ECC=800000341
T.ALB=800000342
T.FLE=800000343
T.DOG=0x146
T.ECCSET=0x1cf
T.ALBAZ=68468459
function T.dog(c) return c:IsSetCard(T.DOG) end
function T.ecc(c) return c:IsSetCard(T.ECCSET) end
function T.dogmon(c) return T.dog(c) and c:IsMonster() end
function T.eccmon(c) return T.ecc(c) and c:IsMonster() end
function T.albaz(c) return c:IsCode(T.ALBAZ) or c:ListsCode(T.ALBAZ) or c:ListsCodeAsMaterial(T.ALBAZ) end
function T.fieldgy(c,f)
 return (not c:IsOnField() or c:IsFaceup()) and f(c)
end
function T.has(tp,f)
 return Duel.IsExistingMatchingCard(T.fieldgy,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil,f)
end
function T.filters(id)
 if id==T.ECC then return T.dog,T.albaz end
 if id==T.ALB then return T.dogmon,T.eccmon end
 return T.ecc,T.albaz
end
function T.eccsearch(c) return (T.dog(c) or T.albaz(c)) and c:IsAbleToHand() end
function T.albtarget(c,e,tp)
 return (T.dogmon(c) or T.eccmon(c)) and (c:IsAbleToHand() or (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)))
end
function T.search(tp,g)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function T.init(c,id)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_HAND)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e,tp)
  local f1,f2=T.filters(id)
  return T.has(tp,f1) or T.has(tp,f2)
 end)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
 end)
 e:SetOperation(function(e,tp) T.summon(e,tp,id) end)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_PHASE|PHASE_END)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCountLimit(1,{id,1})
 e1:SetCondition(function(e) return c:GetTurnID()==Duel.GetTurnCount() and not c:IsReason(REASON_RETURN) end)
 e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) return T.endtarget(e,tp,chk,id) end)
 e1:SetOperation(function(e,tp) T.endop(e,tp,id) end)
 if id==T.ALB then e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON) else e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH) end
 c:RegisterEffect(e1)
end
function T.summon(e,tp,id)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local f1,f2=T.filters(id)
 if not (T.has(tp,f1) and T.has(tp,f2)) then return end
 if id==T.ECC then
  if Duel.IsExistingMatchingCard(T.eccsearch,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
   Duel.BreakEffect()
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   T.search(tp,Duel.SelectMatchingCard(tp,T.eccsearch,tp,LOCATION_DECK,0,1,1,nil))
  end
 elseif id==T.ALB then
  local f=aux.NecroValleyFilter(T.albtarget)
  if Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
   Duel.BreakEffect()
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
   local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
   if not tc then return end
   local a=tc:IsAbleToHand()
   local b=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
   if b and (not a or Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==1) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) elseif a then T.search(tp,Group.FromCards(tc)) end
  end
 else
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_SET_BASE_ATTACK)
  e1:SetValue(2500)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e1)
  local e2=e1:Clone()
  e2:SetCode(EFFECT_SET_BASE_DEFENSE)
  c:RegisterEffect(e2)
  local e3=e1:Clone()
  e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
  e3:SetValue(1)
  c:RegisterEffect(e3)
 end
end
function T.eccend(c) return T.eccmon(c) and not c:IsCode(T.ECC,T.ECC+3) and c:IsAbleToHand() end
function T.fusion(c,e,tp)
 return c:IsType(TYPE_FUSION) and c:ListsCodeAsMaterial(T.ALBAZ) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function T.canset(c,e,tp)
 if c:IsMonster() then
  return not c:IsType(TYPE_LINK|TYPE_TOKEN) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
 end
 return c:IsSpellTrap() and c:IsSSetable() and (c:IsType(TYPE_FIELD) or Duel.GetLocationCount(tp,LOCATION_SZONE)>0)
end
function T.fleend(c,e,tp)
 return T.dog(c) and not c:IsCode(T.FLE,T.FLE+3) and (c:IsAbleToHand() or T.canset(c,e,tp))
end
function T.endtarget(e,tp,chk,id)
 if id==T.ECC then
  if chk==0 then return Duel.IsExistingMatchingCard(T.eccend,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 elseif id==T.ALB then
  if chk==0 then return Duel.IsExistingMatchingCard(T.fusion,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 else
  if chk==0 then return Duel.IsExistingMatchingCard(T.fleend,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 end
end
function T.endop(e,tp,id)
 if id==T.ECC then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  T.search(tp,Duel.SelectMatchingCard(tp,T.eccend,tp,LOCATION_DECK,0,1,1,nil))
 elseif id==T.ALB then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local tc=Duel.SelectMatchingCard(tp,T.fusion,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
  if not tc then return end
  tc:SetMaterial(nil)
  if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
 else
  local f=aux.NecroValleyFilter(T.fleend)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
  local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
  if not tc then return end
  local a,b=tc:IsAbleToHand(),T.canset(tc,e,tp)
  if b and (not a or Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==1) then
   if tc:IsMonster() then
    if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)>0 then Duel.ConfirmCards(1-tp,tc) end
   else Duel.SSet(tp,tc) end
  elseif a then T.search(tp,Group.FromCards(tc)) end
 end
end

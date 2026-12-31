--Dondozo – Tatsugiri Commander
local s,id=GetID()
function s.initial_effect(c)
 Xyz.AddProcedure(c,s.matfilter,nil,2,nil,nil,2,nil,false,s.matcheck)
 c:EnableReviveLimit()
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOGRAVE)
 e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.gycon)
 e1:SetTarget(s.gytg)
 e1:SetOperation(s.gyop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_EQUIP)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetRange(LOCATION_MZONE)
 e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.eqcost)
 e2:SetTarget(s.eqtg)
 e2:SetOperation(s.eqop)
 c:RegisterEffect(e2)
end
function s.lv8(c) return c:IsLevel(8) and c:IsAttribute(ATTRIBUTE_WATER) end
function s.lv4(c) return c:IsLevel(4) and c:IsSetCard(0x24A2) end
function s.matfilter(c) return s.lv8(c) or s.lv4(c) end
function s.matcheck(g,tp,xyz) return g:FilterCount(s.lv8,nil)==#g or g:FilterCount(s.lv4,nil)==#g end
function s.gycon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) end
function s.gyfilter(c) return c:IsSetCard(0x24A2) and c:IsSpellTrap() and c:IsAbleToGrave() end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.gyop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
function s.eqcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
 c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.eqfilter(c)
 return c:IsSetCard(0x24A2) and c:IsMonster() and c:IsLevel(4) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) 
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.eqfilter(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g=Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.eqop(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e) or not s.eqfilter(tc) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 if Duel.Equip(tp,tc,c,true) then
  if tc:IsType(TYPE_UNION) then aux.SetUnionState(tc) end
  local el=Effect.CreateEffect(c)
  el:SetType(EFFECT_TYPE_SINGLE)
  el:SetCode(EFFECT_EQUIP_LIMIT)
  el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  el:SetValue(function(e,cc) return cc==c end)
  el:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(el)
 end
end

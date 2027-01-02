--FURY - Fuel of Cackletta
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_EQUIP|CATEGORY_LEAVE_GRAVE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DELAY)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_TO_GRAVE)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_TOGRAVE)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetCost(aux.bfgcost)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
function s.cfilter(c,e,tp)
 return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) and c:IsMonster() and c:IsSetCard(0x716)
   and c:IsReason(REASON_DESTROY) and c:GetReasonPlayer()==1-tp
   and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT))
   and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.condition(e,tp,eg) return eg:IsExists(s.cfilter,1,nil,e,tp) end
function s.filter(c) return c:IsMonster() and not c:IsForbidden() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_GRAVE,1,nil) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and eg:IsExists(s.cfilter,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_GRAVE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,eg:Filter(s.cfilter,nil,e,tp),1,tp,LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
end
function s.operation(e,tp,eg)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local g=eg:Filter(aux.NecroValleyFilter(s.cfilter),nil,e,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=g:Select(tp,1,1,nil):GetFirst()
 local tc=Duel.GetFirstTarget()
 if Duel.SpecialSummon(rc,0,tp,tp,false,false,POS_FACEUP)>0 and tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
  if Duel.Equip(tp,tc,rc,true) then
   local e1=Effect.CreateEffect(rc)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_EQUIP_LIMIT)
   e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD)
   e1:SetValue(function(e,c) return e:GetLabelObject()==c end)
   e1:SetLabelObject(rc)
   tc:RegisterEffect(e1)
  end
 end
end
function s.tgfilter(c) return c:GetSequence()<5 and c:IsAbleToGrave() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_SZONE,0,1,nil) and Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_SZONE)
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_SZONE,0,1,1,nil):GetFirst()
 if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local sc=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
  if sc then Duel.SendtoGrave(sc,REASON_EFFECT) end
 end
end

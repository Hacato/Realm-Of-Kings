--Extinction Fist
local s,id=GetID()
local SET=0xf102
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE|CATEGORY_SPECIAL_SUMMON)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetCategory(CATEGORY_DESTROY|CATEGORY_LEAVE_GRAVE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.settg)
 e2:SetOperation(s.setop)
 c:RegisterEffect(e2)
end
s.listed_series={SET}
function s.con(e,tp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_MZONE,0,1,nil)
end
function s.spfilter(c,e,tp,atk)
 return c:IsMonster() and c:GetAttack()<atk and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
end
function s.desfilter(c,e,tp)
 return c:IsFaceup() and not c:IsSummonableCard() and c:IsDestructable(e) and Duel.GetMZoneCount(1-tp,c,tp)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,0,LOCATION_GRAVE,1,nil,e,tp,c:GetAttack())
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.desfilter(chkc,e,tp) end
 if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,0,LOCATION_MZONE,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,s.desfilter,tp,0,LOCATION_MZONE,1,1,nil,e,tp)
 local tc=g:GetFirst()
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.max(0,tc:GetBaseAttack())//2)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,1-tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) then return end
 local atk=tc:GetAttack()
 local dmg=math.max(0,tc:GetBaseAttack())//2
 if Duel.Destroy(tc,REASON_EFFECT)==0 or not Duel.GetOperatedGroup():IsContains(tc) then return end
 if dmg>0 then Duel.Damage(1-tp,dmg,REASON_EFFECT) end
 if Duel.GetLocationCount(1-tp,LOCATION_MZONE)<=0 then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,0,LOCATION_GRAVE,1,1,nil,e,tp,atk)
 if #g>0 then Duel.SpecialSummon(g,0,tp,1-tp,false,false,POS_FACEUP) end
end
function s.setfilter(c,e,tp)
 return c:IsFaceup() and c:IsSetCard(SET) and c:IsDestructable(e) and (Duel.GetLocationCount(tp,LOCATION_SZONE)>0 or (c:IsLocation(LOCATION_SZONE) and not c:IsLocation(LOCATION_FZONE)))
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsOnField() and s.setfilter(chkc,e,tp) end
 if chk==0 then return e:GetHandler():IsSSetable(true,tp) and Duel.IsExistingTarget(s.setfilter,tp,LOCATION_ONFIELD,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_ONFIELD,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.setop(e,tp)
 local tc=Duel.GetFirstTarget()
 local c=e:GetHandler()
 if not tc or not tc:IsRelateToEffect(e) or Duel.Destroy(tc,REASON_EFFECT)==0 or not Duel.GetOperatedGroup():IsContains(tc) then return end
 if c:IsRelateToEffect(e) and c:IsSSetable() and Duel.SSet(tp,c)>0 then
  local e1=Effect.CreateEffect(c)
  e1:SetDescription(3300)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  e1:SetValue(LOCATION_REMOVED)
  c:RegisterEffect(e1)
 end
end

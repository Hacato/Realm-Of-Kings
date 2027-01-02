--Red-Eyes Graverobber
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND|CATEGORY_LEAVE_GRAVE)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCondition(function(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_MZONE,0,1,nil) end)
 e:SetCost(Cost.PayLP(1500))
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={SET}
function s.filter(c,e,tp)
 if c:IsMonster() then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 if c:IsSpell() then return c:IsAbleToHand() end
 if c:IsTrap() then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:IsSSetable(true,tp) end
 return false
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc,e,tp) end
 if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.filter),tp,0,LOCATION_GRAVE,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.filter),tp,0,LOCATION_GRAVE,1,1,nil,e,tp)
 local tc=g:GetFirst()
 Duel.SetOperationInfo(0,tc:IsMonster() and CATEGORY_SPECIAL_SUMMON or tc:IsSpell() and CATEGORY_TOHAND or CATEGORY_LEAVE_GRAVE,g,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not aux.NecroValleyFilter(s.filter)(tc,e,tp) then return end
 if tc:IsMonster() then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
 elseif tc:IsSpell() then Duel.SendtoHand(tc,tp,REASON_EFFECT)
 elseif Duel.SSet(tp,tc)>0 then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
  e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
 end
end

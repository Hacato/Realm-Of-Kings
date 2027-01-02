--Eclipse Larva
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0));e1:SetCategory(CATEGORY_SPECIAL_SUMMON);e1:SetType(EFFECT_TYPE_IGNITION);e1:SetRange(LOCATION_HAND);e1:SetCountLimit(1,id)
 e1:SetCondition(function(e,tp) local g=Duel.GetMatchingGroup(Card.IsMonster,tp,LOCATION_GRAVE,0,nil);return #g>0 and not g:IsExists(function(x) return not x:IsAttribute(ATTRIBUTE_DARK) end,1,nil) end)
 e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end end)
 e1:SetOperation(function(e,tp) if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  local ex=Effect.CreateEffect(c);ex:SetType(EFFECT_TYPE_SINGLE);ex:SetCode(EFFECT_ADD_TYPE);ex:SetValue(TYPE_TUNER);ex:SetReset(RESET_EVENT|RESETS_STANDARD);c:RegisterEffect(ex)
 end end);c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c);e2:SetDescription(aux.Stringid(id,1));e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O);e2:SetCode(EVENT_BE_MATERIAL);e2:SetProperty(EFFECT_FLAG_DELAY);e2:SetCountLimit(1,{id,1})
 e2:SetCondition(function(e,tp,eg,ep,ev,re,r) local rc=c:GetReasonCard();return rc and (r&(REASON_RITUAL|REASON_SYNCHRO))~=0 and rc:IsRace(RACE_DRAGON) and rc:IsAttribute(ATTRIBUTE_DARK) end)
 e2:SetOperation(function(e,tp) local rc=c:GetReasonCard();if rc and rc:IsFaceup() and rc:IsLocation(LOCATION_MZONE) and rc:IsControler(tp) then local ex=Effect.CreateEffect(c);ex:SetType(EFFECT_TYPE_SINGLE);ex:SetCode(EFFECT_INDESTRUCTABLE_BATTLE);ex:SetValue(1);ex:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2);rc:RegisterEffect(ex) end end);c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c);e3:SetDescription(aux.Stringid(id,2));e3:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DEFCHANGE);e3:SetType(EFFECT_TYPE_QUICK_O);e3:SetCode(EVENT_FREE_CHAIN);e3:SetRange(LOCATION_GRAVE);e3:SetCountLimit(1,{id,2});e3:SetProperty(EFFECT_FLAG_CARD_TARGET);e3:SetCost(Cost.SelfBanish)
 e3:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,chkc) local f=aux.FaceupFilter(Card.IsAttribute,ATTRIBUTE_DARK);if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc) end;if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) end;Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil) end)
 e3:SetOperation(function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE,EFFECT_CANNOT_DIRECT_ATTACK}) do local ex=Effect.CreateEffect(c);ex:SetType(EFFECT_TYPE_SINGLE);ex:SetCode(code);ex:SetValue(code==EFFECT_CANNOT_DIRECT_ATTACK and 1 or 500);ex:SetReset(RESETS_STANDARD_PHASE_END);tc:RegisterEffect(ex) end end end);c:RegisterEffect(e3)
end
s.listed_series={0x4b2}

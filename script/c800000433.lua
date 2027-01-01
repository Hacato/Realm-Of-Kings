--Fancy HERO Cindy Testarossa
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,aux.FilterBoolFunction(Card.IsSetCard,0x9008),aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_FIRE))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_HANDES+CATEGORY_DAMAGE)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_BATTLE_DESTROYING)
 e2:SetCondition(s.con)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={0x9008}
function s.con(e,tp)
 local tc=e:GetHandler():GetBattleTarget()
 return tc and tc:IsLocation(LOCATION_GRAVE)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
 Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,1-tp,1)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 local typ,lv=tc:GetType(),tc:GetLevel()
 if Duel.SendtoGrave(tc,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
 if (typ&TYPE_MONSTER)~=0 and lv>0 then Duel.Damage(1-tp,lv*300,REASON_EFFECT)
 elseif (typ&TYPE_SPELL)~=0 then
  if c:IsRelateToEffect(e) and c:IsFaceup() and c:CanChainAttack() then Duel.ChainAttack() end
 elseif (typ&TYPE_TRAP)~=0 then
  if c:IsRelateToEffect(e) then Duel.Destroy(c,REASON_EFFECT) end
 end
end

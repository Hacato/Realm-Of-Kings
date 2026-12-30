--Dragon Slayer - Gajeel
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,function(c) return not c:IsType(TYPE_TOKEN) end,2,2,function(g) return g:GetClassCount(Card.GetRace)==1 end)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_IMMUNE_EFFECT)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetValue(function(e,te) return te:IsMonsterEffect() and te:GetOwnerPlayer()~=e:GetHandlerPlayer() end)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetTarget(s.lvtg)
 e1:SetOperation(s.lvop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_ATKCHANGE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_ATTACK_ANNOUNCE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,id)
 e2:SetTarget(s.atktg)
 e2:SetOperation(s.atkop)
 c:RegisterEffect(e2)
end
function s.lvfilter(c) return c:IsFaceup() and c:HasLevel() and not c:IsLevel(3) end
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetLinkedGroup():IsExists(s.lvfilter,1,nil) end
end
function s.lvop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 for tc in c:GetLinkedGroup():Filter(s.lvfilter,nil):Iter() do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_CHANGE_LEVEL)
  e1:SetValue(3)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
 end
end
function s.atkfilter(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsLinked() end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.atkfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
function s.atkop(e,tp)
 local tc=Duel.GetFirstTarget()
 local c=e:GetHandler()
 if tc:IsRelateToEffect(e) and tc:IsFaceup() and c:IsRelateToEffect(e) then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(tc:GetRank()*400)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE)
  c:RegisterEffect(e1)
 end
end

--Psybernated Warrior Kanako
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 Pendulum.AddProcedure(c);p.scale(c)
 p.effect(c,0,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_PZONE,1,nil,EFFECT_FLAG_CARD_TARGET,nil,nil,s.tg,s.op)
 p.effect(c,1,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_BATTLE_START,nil,1,CATEGORY_REMOVE,nil,s.bcon,nil,s.btg,s.bop)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) end
 if chk==0 then return Duel.IsExistingTarget(Card.IsMonster,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,Card.IsMonster,tp,0,LOCATION_MZONE,1,1,nil)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) then return end
 for _,code in ipairs({EFFECT_CANNOT_ATTACK_ANNOUNCE,EFFECT_CANNOT_CHANGE_POSITION}) do
  local e1=Effect.CreateEffect(e:GetHandler());e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(code);e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END);tc:RegisterEffect(e1)
 end
end
function s.bcon(e,tp) local tc=e:GetHandler():GetBattleTarget();return tc and tc:IsControler(1-tp) end
function s.filter(c) return c:IsFaceup() and c:IsRace(RACE_PSYCHIC) and c:IsAbleToRemove() end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk)
 local tc=e:GetHandler():GetBattleTarget()
 if chk==0 then return tc and tc:IsAbleToRemove() and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,tc,1,0,0)
end
function s.bop(e,tp)
 local tc=e:GetHandler():GetBattleTarget()
 if not tc or not tc:IsLocation(LOCATION_MZONE) or not tc:IsAbleToRemove() then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
 if #g==0 then return end
 g:AddCard(tc);p.temp(e:GetHandler(),g,tp,PHASE_STANDBY)
end

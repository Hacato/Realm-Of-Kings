--Veda Samsara
--Original Japanese source; fan card implementation by Maren Vale
local s,id=GetID()
local codes={0x202,0x199,0x17c,0x182,0x18a,0x191}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsType,TYPE_EFFECT),2,99)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetCode(EFFECT_MATERIAL_CHECK)
 e0:SetValue(s.matcheck)
 c:RegisterEffect(e0)
 local ops={s.cardop,s.battleop,s.atkop,s.gyop,s.rmop,s.drawop}
 local tgs={s.selftg,s.selftg,s.selftg,s.gytg,s.rmtg,s.drawtg}
 local cats={0,0,CATEGORY_ATKCHANGE,CATEGORY_TOGRAVE,CATEGORY_REMOVE,CATEGORY_DRAW}
 for i=1,6 do
  local idx=i
  local e1=Effect.CreateEffect(c)
  e1:SetDescription(aux.Stringid(id,i-1))
  e1:SetCategory(cats[i])
  e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
  e1:SetCode(EVENT_SPSUMMON_SUCCESS)
  e1:SetProperty(EFFECT_FLAG_DELAY)
  e1:SetCountLimit(1,{id,i-1})
  e1:SetLabelObject(e0)
  e1:SetCondition(function(e)
   return e:GetHandler():IsLinkSummoned() and (e:GetLabelObject():GetLabel()&(1<<(idx-1)))~=0
  end)
  e1:SetTarget(tgs[i])
  e1:SetOperation(ops[i])
  c:RegisterEffect(e1)
 end
end
s.listed_series={table.unpack(codes)}
function s.matcheck(e,c)
 local mg=c:GetMaterial()
 local mask=0
 for i,sc in ipairs(codes) do
  if mg:IsExists(Card.IsSetCard,1,nil,sc,c,SUMMON_TYPE_LINK,e:GetHandlerPlayer()) then mask=mask|(1<<(i-1)) end
 end
 e:SetLabel(mask)
end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsFaceup() end
end
function s.protect(e,code)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(code)
 e1:SetValue(1)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
end
function s.cardop(e,tp) s.protect(e,EFFECT_INDESTRUCTABLE_EFFECT) end
function s.battleop(e,tp) s.protect(e,EFFECT_INDESTRUCTABLE_BATTLE) end
function s.atkop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SET_ATTACK_FINAL)
 e1:SetValue(c:GetAttack()*2)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
end
function s.gyfilter(c) return c:IsMonster() and c:IsAbleToGrave() end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.gyop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
function s.rmfilter(c,tp)
 return c:IsAbleToRemove(tp,POS_FACEDOWN)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,tp) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end
function s.rmop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil,tp)
 if #g>0 then Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT) end
end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drawop(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end

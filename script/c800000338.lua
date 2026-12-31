--Lunar Eclipse Celestial Wing Dragon
--Original card by YudicBear12; EDOPro implementation for Realm of Kings
local s,id=GetID()
local ECLIPSE=0x4b2
local SUPREME=0xf8
local CLEAR=0xff
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 c:EnableReviveLimit()
 c:AddMustBePendulumSummoned()
 --Cannot be Normal Summoned/Set
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_CANNOT_SUMMON)
 c:RegisterEffect(e0)
 local e0a=e0:Clone()
 e0a:SetCode(EFFECT_CANNOT_MSET)
 c:RegisterEffect(e0a)
 --Pendulum Summon only DARK and LIGHT
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CANNOT_NEGATE)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetRange(LOCATION_PZONE)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,sc,p,st) return (st&SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM and not sc:IsAttribute(ATTRIBUTE_DARK|ATTRIBUTE_LIGHT) end)
 c:RegisterEffect(e1)
 --Treat a monster as Clear Wing only for a Supreme King Synchro Summon
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetRange(LOCATION_PZONE)
 e2:SetCountLimit(1,{id,0})
 e2:SetTarget(s.settg)
 e2:SetOperation(s.setop)
 c:RegisterEffect(e2)
 --Pendulum Summoned from hand: turn a DARK monster into a Tuner
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(function(e) local c=e:GetHandler() return c:IsSummonType(SUMMON_TYPE_PENDULUM) and c:IsSummonLocation(LOCATION_HAND) end)
 e3:SetTarget(s.tuntg)
 e3:SetOperation(s.tunop)
 c:RegisterEffect(e3)
 --One Eclipse/Supreme King Pendulum monster can attack directly
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_MZONE)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e4:SetCountLimit(1,{id,2})
 e4:SetTarget(s.dirtg)
 e4:SetOperation(s.dirop)
 c:RegisterEffect(e4)
end
s.listed_series={ECLIPSE,SUPREME,CLEAR}
function s.setfilter(c)
 return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_DARK) and c:IsLevel(5,6,7)
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.setfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.setfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetDescription(aux.Stringid(id,3))
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
 e1:SetCode(EFFECT_ADD_SETCODE)
 e1:SetValue(CLEAR)
 e1:SetOperation(function(sc,st,p) return sc and sc:IsSetCard(SUPREME) and sc:IsType(TYPE_SYNCHRO) and ((st&MATERIAL_SYNCHRO)~=0 or (st&SUMMON_TYPE_SYNCHRO)==SUMMON_TYPE_SYNCHRO) end)
 e1:SetReset(RESETS_STANDARD_PHASE_END)
 tc:RegisterEffect(e1)
end
function s.tunfilter(c)
 return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:HasLevel() and c:IsLevelBelow(5)
end
function s.tuntg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.tunfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.tunfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.tunfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.tunop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_ADD_TYPE)
 e1:SetValue(TYPE_TUNER)
 e1:SetReset(RESETS_STANDARD_PHASE_END)
 tc:RegisterEffect(e1)
end
function s.dirfilter(c)
 return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsSetCard({ECLIPSE,SUPREME})
end
function s.dirtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.dirfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.dirfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.dirfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.dirop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 --Restrictions last for the turn, even if this card leaves the field
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
 e1:SetTargetRange(LOCATION_MZONE,0)
 local fid=tc:GetFieldID()
 e1:SetTarget(function(e,mc) return mc~=tc or mc:GetFieldID()~=fid end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e2:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
 e2:SetTargetRange(0,1)
 e2:SetValue(HALF_DAMAGE)
 e2:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e2,tp)
 if tc:IsRelateToEffect(e) and tc:IsFaceup() then
  local e3=Effect.CreateEffect(c)
  e3:SetType(EFFECT_TYPE_SINGLE)
  e3:SetCode(EFFECT_DIRECT_ATTACK)
  e3:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e3)
 end
end

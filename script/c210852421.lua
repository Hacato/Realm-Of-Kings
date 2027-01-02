--Red-Eyes Thousand Dragon
local s,id=GetID()
function s.initial_effect(c)
	--fusion material
	c:EnableReviveLimit()
	Fusion.AddProcMix(c,true,true,58257569,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER))
    --Normal monster
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_ADD_TYPE)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetValue(TYPE_NORMAL)
	c:RegisterEffect(e1)
 local en=e1:Clone()
 en:SetCode(EFFECT_REMOVE_TYPE)
 en:SetValue(TYPE_EFFECT)
 c:RegisterEffect(en)
    --Duel status
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_GEMINI))
	e2:SetCode(EFFECT_GEMINI_STATUS)
	c:RegisterEffect(e2)
    --Apply effect
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(s.con)
	e3:SetTarget(s.tg)
	e3:SetOperation(s.op)
	c:RegisterEffect(e3)
end
s.material={58257569}
s.listed_names={58257569}
s.material_setcode={0x3b}
function s.con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_FUSION)
end
function s.filter(c)
 if not c:IsSetCard(0x3b) or not c:IsSpellTrap() then return false end
 if c:IsNormalSpell() then return c:IsAbleToDeck() and c:CheckActivateEffect(true,true,false)~=nil end
 return c:IsSSetable()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,1,nil)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not (tc and tc:IsRelateToEffect(e) and aux.NecroValleyFilter(s.filter)(tc)) then return end
 if tc:IsNormalSpell() then
  local te,ceg,cep,cev,cre,cr,crp=tc:CheckActivateEffect(true,true,true)
  if not te then return end
  local tg=te:GetTarget()
  local op=te:GetOperation()
  Duel.ClearTargetCard()
  e:SetLabel(te:GetLabel())
  e:SetLabelObject(te:GetLabelObject())
  if tg then tg(e,tp,ceg or Group.CreateGroup(),cep or PLAYER_NONE,cev or 0,cre or e,cr or REASON_EFFECT,crp or PLAYER_NONE,1) end
  local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
  if g then for etc in g:Iter() do etc:CreateEffectRelation(e) end end
  if op then op(e,tp,ceg or Group.CreateGroup(),cep or PLAYER_NONE,cev or 0,cre or e,cr or REASON_EFFECT,crp or PLAYER_NONE) end
  if tc:IsLocation(LOCATION_GRAVE) then Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 else
  if tc:IsSSetable() and Duel.SSet(tp,tc)>0 then
   if tc:IsQuickPlaySpell() or tc:IsTrap() then
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(tc:IsTrap() and EFFECT_TRAP_ACT_IN_SET_TURN or EFFECT_QP_ACT_IN_SET_TURN)
    e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e1:SetReset(RESETS_STANDARD_PHASE_END)
    tc:RegisterEffect(e1)
   end
  end
 end
end
